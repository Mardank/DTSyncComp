function result_leader = leader_opt_problem(K, lambda_k, sim_env, sim_param, sim_setting)
%LEADER_OPT_PROBLEM Summary of this function goes here
%   Detailed explanation goes here

%% === Compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_env, sim_param);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_env, sim_param, sim_setting);

T_compression_k = sim_env.Data_k ./ sim_env.compression_freq_k ...
    .* func_compression_complexity(compression_ratio_k, sim_param);
T_total_compression = sum(T_compression_k);

%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_quiet true

	% === Optimization Variables ===
	variable bandwidth_k(K);
    variable rate_k(K) nonnegative;
	
    variable T_total_transmission
    
    c_k = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;

    % = Transmission time =
    T_transmission_k = sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
    % T_transmission_k = sim_env.Data_k  .* inv_pos(rate_tmp .* compression_ratio_k);

	% === Objective Function ===
	minimize(T_total_transmission)

	% === Optimization Constraints ===
	subject to
        T_total_transmission >= sum(T_transmission_k);

		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;
	    
        % C3 - Communication rate
        for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			>= rate_k(k);
        end
        % (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) ...
		% 	>= rate_k;
cvx_end

if cvx_status ~= "Solved"
    fprintf('CVX status r_k is "%s"\n', cvx_status)
end

%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_quiet true

	% === Optimization Variables ===
    variable processing_freq_server_k(K);

    variable T_total_processing;
    variable T_processing_k(K);

	% === Objective Function ===
	minimize(T_total_processing)

	% === Optimization Constraints ===
	subject to
        T_total_processing >= sum(T_processing_k);

		% C2 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

        % = DT processing time = 
        pow_p(T_processing_k, -1) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
cvx_end

% cvx_optval
% rate_tmp = zeros(K, 1);
% 
% for k = 1:K
%     rate_tmp(k) = (-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2);
% end

if cvx_status ~= "Solved"
    fprintf('CVX status f_k^{DT} is "%s"\n', cvx_status)
end


T_out = T_total_compression + T_total_transmission + T_total_processing;

result_leader = struct( ...
    'rate_k', rate_k, ...
    'bandwidth_k', bandwidth_k, ...
    'processing_freq_server_k', processing_freq_server_k, ...
    'compression_ratio_k', compression_ratio_k, ...
    'T_opt', T_out ...
    );
end

