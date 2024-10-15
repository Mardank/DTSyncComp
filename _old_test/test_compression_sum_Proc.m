close all
clear

K = 4;

% Load the system structures
sim_param = get_param_struct();
sim_env = get_env_struct(K, sim_param);

% sim_env.Data_k = sim_env.Data_k .* linspace(0.5, 1.5, K).';
% sim.param = sim_param.B;
% sim_env.P_kmax = sim_env.P_kmax * 10;
% sim_param.compression_alg_const = 4;
% sim_env.compression_freq_k = sim_env.compression_freq_k * 10;
% sim_env.complexity_k = sim_env.complexity_k;
% sim_param.C_DT = sim_param.C_DT ./ 1e4;

% sim_env.GU_pos = [25, 50, 75; 30, 30, 30; 0, 0, 0];
% sim_env.BS_pos = [25; 70; 0];

cvx_begin
	cvx_solver mosek
	% cvx_precision low
	
	%% === Optimization Variables ===
	variable bandwidth_k(K);
    variable rate_k(K) nonnegative;

	variable compression_ratio_k(K);
	variable processing_freq_server_k(K);

	variable T_compression_k(K);
	variable T_transmission_k(K);
	variable T_processing_k(K);
	
    c_k = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;

	%% === Objective Function ===
	minimize(sum(T_compression_k + T_transmission_k + T_processing_k))

	%% === Optimization Constraints ===
	subject to
		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;

		% C2 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

        % C3 - Communication rate
        for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			>= rate_k(k);
        end

		% C5a - Compression time
		(sim_env.Data_k .* (exp(compression_ratio_k .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const)))./sim_env.compression_freq_k <= T_compression_k;
		
		% C5b - Transmission time
		for k = 1:K
			rate_k(k) ...
			>= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
		end
		% bandwidth_k .* log2(1 + (sim_param.P_kmax_equal .* pow_pos(abs(sim_env.H_k),3))./(bandwidth_k .* sim_param.N_0)) >= sim_env .* Data_k ./ (T_transmission_k .* compression_ratio_k);
	
		% C5c - Processing time
		sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k) <= T_processing_k;
cvx_end

%% Plot
compression_ratio_span = linspace(1, 4, 100);

figure(1)
set(gcf, 'Windowstyle', 'docked')
hold on;
grid on;

rate_k = bandwidth_k .* log2(1 + (sim_env.P_kmax .* abs(sim_env.H_k).^2)./(bandwidth_k .* sim_param.N_0));

for k = 1:K
	time_compression = (sim_env.Data_k(k) .* (exp(compression_ratio_span .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const)))./sim_env.compression_freq_k(k);
	
	time_transmission = sim_env.Data_k(k) ./ (compression_ratio_span .* rate_k(k));
	
	time_processing = sim_env.Data_k(k) .* sim_env.complexity_k(k) .* inv_pos(processing_freq_server_k(k));

	plot(compression_ratio_span, time_compression + time_transmission + time_processing)
	plot(compression_ratio_k(k), T_compression_k(k) + T_transmission_k(k) + T_processing_k(k), "r*")
end

title('Completion Time over the compression ratio')
xlabel('Compression ratio')

fig_setting = plot_setting(sim_env, sim_param);
set(gcf, 'Windowstyle', 'docked')

%% Test follower compression ratio solution
figure
set(gcf, 'Windowstyle', 'docked')
hold on;
grid on;

rate_k = bandwidth_k .* log2(1 + (sim_env.P_kmax .* abs(sim_env.H_k).^2)./(bandwidth_k .* sim_param.N_0));

for k = 1:K
	follower_compression_ratio = 2/sim_param.compression_alg_const .* lambertw(1/2 * sqrt((sim_param.compression_alg_const * sim_env.compression_freq_k(k))/(rate_k(k))));

	time_compression = (sim_env.Data_k(k) .* (exp(compression_ratio_span .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const)))./sim_env.compression_freq_k(k);
	
	time_transmission = sim_env.Data_k(k) ./ (compression_ratio_span .* rate_k(k));
	
	plot(compression_ratio_span, time_compression + time_transmission)
	plot(compression_ratio_k(k), T_compression_k(k) + T_transmission_k(k), "r*")
end

title('Followers closedform solution')
xlabel('Compression ratio')

