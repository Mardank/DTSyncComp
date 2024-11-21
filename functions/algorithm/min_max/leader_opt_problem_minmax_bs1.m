function result_leader = leader_opt_problem_minmax_bs1(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM Summary of this function goes here
%   Detailed explanation goes here

K = sim_struct.K;

sim_struct.channel_h_k = load('test_channel.mat').sim_struct.channel_h_k;
sim_struct.channel_h_k = ones(K, 1) * mean(sim_struct.channel_h_k);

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
        % (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) >= rate_k


        % = Transmission time =
        % T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
        
		for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) / 1e3...
			>= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)])  / 1e3;
        end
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

rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);

T_out = max(T_compression_k + T_transmission_k + T_processing_k);

bandwidth_k_v2 = ones(K, 1) * sim_struct.sim_param.B;
T_transmission_k_v2 = func_T_transmission(compression_ratio_k, bandwidth_k_v2, sim_struct);
[T_compression_k, T_transmission_k_v2, T_processing_k];

T_out_v2 = max(T_compression_k + T_transmission_k_v2 + T_processing_k);

[T_out, T_out_v2];


result_leader = struct( ...
    'rate_k', rate_k, ...
    'bandwidth_k', bandwidth_k, ...
    'processing_freq_server_k', processing_freq_server_k, ...
    'compression_ratio_k', compression_ratio_k, ...
    'T_compression_k', T_compression_k, ...
    'T_transmission_k', T_transmission_k, ...
    'T_processing_k', T_processing_k, ...
    'T_opt', T_out ...
    );
end

