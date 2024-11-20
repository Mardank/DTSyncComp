function result_leader = leader_opt_problem_minmax_bs2(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM Summary of this function goes here
%   Detailed explanation goes here

K = sim_struct.K;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_env, sim_param, sim_setting);

T_compression_k = sim_env.Data_k ./ sim_env.compression_freq_k ...
    .* func_compression_complexity(compression_ratio_k, sim_struct);

%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_precision medium
    cvx_quiet true

	% === Optimization Variables ===
	% variable bandwidth_k(K);
	bandwidth_k = ones(K, 1) * sim_param.B/K;

    variable processing_freq_server_k(K);
	% processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;
    
    % variable rate_k(K) nonnegative

    variable T_transmission_k(K);
    variable T_processing_k(K);

    % T_processing_k = (sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k));

    variable T_total
    
    c_k = get_c_k(sim_struct);

    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

	% === Objective Function ===
	minimize(T_total)

	% === Optimization Constraints ===
	subject to
        T_total >= T_compression_k + T_transmission_k + T_processing_k;

		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;
	    
		% C2 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

        % C3 - Communication rate
        % for k = 1:K
		% 	(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
		% 	>= rate_k(k);
        % end
        % (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) >= rate_k

        % = Transmission time =
        T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);

        % = DT processing time = 
        pow_p(T_processing_k, -1) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
        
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

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

T_out = max(T_compression_k + T_transmission_k + T_processing_k);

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

