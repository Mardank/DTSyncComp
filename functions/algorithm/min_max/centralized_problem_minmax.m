function result_leader = centralized_problem_minmax(sim_struct)
%CENTRALIZED_PROBLEM Summary of this function goes here
%   Detailed explanation goes here

K = sim_struct.K;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_precision low
    % cvx_quiet true

	% === Optimization Variables ===
	variable bandwidth_k(K) nonnegative;
	
	variable compression_ratio_k(K);
	variable processing_freq_server_k(K);

	variable T_compression_k(K);
	variable T_transmission_k(K);
	variable T_processing_k(K);
    
    variable T_total;

    c_k = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;

	%% === Objective Function ===
	minimize(T_total)

	%% === Optimization Constraints ===
	subject to
		T_compression_k + T_transmission_k + T_processing_k <= T_total
    
        % C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;
	    
		% C2 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

		% C5a - Compression time
		(sim_env.Data_k .* (exp(compression_ratio_k .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const)))./sim_env.compression_freq_k <= T_compression_k;
		
		% C5b - Transmission time
		for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ./ 1e-4 ...
			>= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]) ./ 1e-4;
        end
		% (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) ...
        %     >= sim_env.Data_k .* prod_inv([T_transmission_k.'; compression_ratio_k.']).'

		% C5c - Processing time
		sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k) <= T_processing_k;
cvx_end

if cvx_status ~= "Solved"
    fprintf('\t\t\tCVX status is "%s"\n', cvx_status)
    error('The centralized_problem_minmax failed while solving the centralized problem!')
end

T_out = max(T_compression_k + T_transmission_k + T_processing_k);

result_leader = struct( ...
    'bandwidth_k', bandwidth_k, ...
    'compression_ratio_k', compression_ratio_k, ...
    'processing_freq_server_k', processing_freq_server_k, ...
    'T_compression_k', T_compression_k, ...
    'T_transmission_k', T_transmission_k, ...
    'T_processing_k', T_processing_k, ...
    'T_opt', T_out ...
    );
end

