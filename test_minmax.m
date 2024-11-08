close all
clear

K = 4;
rng(2)

% Load the system structures
sim_struct = get_complete_struct(K);

sim_param = sim_struct.sim_param;
sim_env = sim_struct.sim_env;

default_P_kmax = sim_env.P_kmax;
default_complexity_k = sim_struct.sim_env.complexity_k;
default_compression_freq_k = sim_env.compression_freq_k;

sim_env.P_kmax = default_P_kmax .*  [0.2; 0.8; 1.2; 1.8];
% sim_env.complexity_k = default_complexity_k .* [0.2; 0.8; 1.2; 1.8];
% sim_env.compression_freq_k = default_compression_freq_k .* [0.2; 0.8; 1.2; 1.8];

cvx_begin
	cvx_solver mosek
    cvx_precision medium
	
	%% === Optimization Variables ===
	variable bandwidth_k(K) nonnegative;
    variable rate_k(K) nonnegative;
	variable compression_ratio_k(K) nonnegative;
	variable processing_freq_server_k(K) nonnegative;

	variable T_total nonnegative;

	variable T_compression_k(K) nonnegative;
	variable T_transmission_k(K) nonnegative;
	variable T_processing_k(K);
	
    c_k = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;

    % rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

	%% === Objective Function ===
	minimize(T_total)

	%% === Optimization Constraints ===
	subject to
		% C1 - Constraint bandwidth
        const_C1 = 1;
		sum(bandwidth_k) / const_C1 <= sim_param.B / const_C1;

		% C2 - Maximum and Minimum compression ratio
		1 <= compression_ratio_k <= 3;

		% C3 - Constraint processing frequency
        const_C3 = 1;
		sum(processing_freq_server_k) / const_C3 <= sim_param.C_DT / const_C3;

		% C4 - Total time 
		(T_compression_k + T_transmission_k + T_processing_k) <= T_total;
		
		% C5a - Compression time
		% exp(compression_ratio_k .* sim_param.compression_alg_const) <= (T_compression_k .* sim_env.compression_freq_k + exp(sim_param.compression_alg_const)) ./ sim_env.Data_k;
        for k = 1:K
            % constrains y > 0, y*exp(x/y) <= z as {x,y,z} == exponential(1)
            {compression_ratio_k(k) .* sim_param.compression_alg_const, 1, ...
                (T_compression_k(k) .* sim_env.compression_freq_k(k) + exp(sim_param.compression_alg_const)) ./ sim_env.Data_k(k)} == exponential(1);
        end


		% C5b - Transmission time
		for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			>= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
        end
        % (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) >= rate_k
		% rate_k >= sim_env.Data_k .* prod_inv([T_transmission_k.'; compression_ratio_k.']).'

		% C5c - Processing time
        const_C5c = 1e3;
		% (sim_env.Data_k .* sim_env.complexity_k .* pow_p(processing_freq_server_k, -1))  ...
        %     <= T_processing_k;
		(processing_freq_server_k)  ...
            >= (sim_env.Data_k .* sim_env.complexity_k) .* inv_pos(T_processing_k);
cvx_end

%% Plot
compression_ratio_span = linspace(1, 2, 100);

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

%% Test follower compression ratio solution
figure
set(gcf, 'Windowstyle', 'docked')
hold on;
grid on;

% bandwidth_k = bandwidth_k .* [1/3; 89/4; 5/2];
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

