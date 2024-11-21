clear
close all 

load("test_bs1_data.mat")

K = sim_struct.K;

sim_struct.sim_param.B = sim_struct.sim_param.B;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_struct);

% variable processing_freq_server_k(K);
processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_precision medium
    cvx_quiet true

	% === Optimization Variables ===
	variable bandwidth_k(K) nonnegative;

    % variable rate_k(K) nonnegative

    variable T_transmission_k(K) nonnegative;
    % variable T_processing_k(K);

    variable T_total
    
    c_k = get_c_k(sim_struct);

    % rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

	% === Objective Function ===
	minimize(T_total)

	% === Optimization Constraints ===
	subject to
        T_total >= T_compression_k + T_transmission_k + T_processing_k;

		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;
	    
        % C3 - Communication rate
        % for k = 1:K
		% 	(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
		% 	>= rate_k(k);
        % end
        (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) ...
            >= sim_env.Data_k .* inv_pos(T_transmission_k) ./ compression_ratio_k


        % = Transmission time =
        % T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
        
		% C5b - Transmission time
		% for k = 1:K
		% 	(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
		% 	>= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
        % end
cvx_end

if cvx_status ~= "Solved"
    fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
end

% cvx_optval
% rate_tmp = zeros(K, 1);
% 
% for k = 1:K
%     rate_tmp(k) = (-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2);
% end

T_compression_k_v1 = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k_v1 = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k_v1 = func_T_processing(processing_freq_server_k, sim_struct);

[T_compression_k_v1, T_transmission_k_v1, T_processing_k_v1, ...
    T_compression_k_v1 + T_transmission_k_v1 + T_processing_k_v1]

T_out = max(T_compression_k_v1 + T_transmission_k_v1 + T_processing_k_v1)

bandwidth_k_v2 = ones(K, 1) * sim_struct.sim_param.B/K;
T_transmission_k_v2 = func_T_transmission(compression_ratio_k, bandwidth_k_v2, sim_struct);
[T_compression_k_v1, T_transmission_k_v2, T_processing_k_v1, ...
    T_compression_k_v1 + T_transmission_k_v2 + T_processing_k_v1]

T_out_v2 = max(T_compression_k_v1 + T_transmission_k_v2 + T_processing_k_v1)

%%
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

figure(1)
hold off
range_bandwidth = logspace(log10(0.01), log10(sim_struct.sim_param.B), 100);
rate_k = range_bandwidth .* log2(1 + c_k./range_bandwidth);
plot(range_bandwidth, rate_k);
hold on
grid on
plot(bandwidth_k, bandwidth_k .* log2(1 + c_k./bandwidth_k), 'ro')
xlabel("bandwidth $b_k$ [Hz]")
ylabel("rate $r_k$")
legend("k=1", "k=2", "k=3", "k=4", "CVX")
title("Data rate over the bandwidth")

figure(2)
hold off
range_bandwidth = logspace(-2, log10(sim_struct.sim_param.B), 100);
rate_k = range_bandwidth .* log2(1 + c_k./range_bandwidth);

T_trans_over_bandwidth = zeros(K, 100);
for k = 1:K
    T_trans_over_bandwidth(k, :) = sim_struct.sim_env.Data_k(k) ./ (rate_k(k, :) .* compression_ratio_k(k));
end

loglog(range_bandwidth, T_compression_k_v1 + T_processing_k_v1 + T_trans_over_bandwidth)
hold on
grid on
plot(bandwidth_k, T_transmission_k_v1 + T_compression_k_v1 + T_processing_k_v1, 'ro-')
xlabel("bandwidth $b_k$ [Hz]")
ylabel("$T_k^\mathrm{comp} + T_k^\mathrm{tr} + T_k^\mathrm{DT}$")
legend("k=1", "k=2", "k=3", "k=4", "CVX")
title("Completion time over the bandwidth")
