function result_leader = centralized_problem_minmax(sim_struct)
%CENTRALIZED_PROBLEM Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

K = sim_struct.K;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Transmission time ===

cvx_begin
	cvx_solver mosek
	cvx_precision medium
	cvx_quiet true

	%% === Optimization Variables ===
	variable bandwidth_k(K) nonnegative;
    variable rate_k(K);
	variable compression_ratio_k(K);
	% variable processing_freq_server_k(K) nonnegative;
	processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;

	variable T_total nonnegative;
	variable T_compression_k(K);
	variable T_transmission_k(K);
	variable T_processing_k(K);
	
    c_k = get_c_k(sim_struct);

	%% === Objective Function ===
	minimize(T_total)

	%% === Optimization Constraints ===
	subject to
		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;

		% C2 - Maximum and Minimum compression ratio
		1 <= compression_ratio_k <= sim_env.compression_ratio_max_k;

		% C3 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

		% C4 - Total time 
		(T_compression_k + T_transmission_k + T_processing_k) <= T_total;
		
		% C5a - Compression time
		% exp(compression_ratio_k .* sim_param.compression_alg_const) <= (T_compression_k .* sim_env.compression_freq_k + exp(sim_param.compression_alg_const)) ./ sim_env.Data_k;
        for k = 1:K
            % constrains y > 0, y*exp(x/y) <= z as {x,y,z} == exponential(1)
            {compression_ratio_k(k) .* sim_param.compression_alg_const, 1, ...
                (T_compression_k(k) .* sim_env.compression_freq_k(k) ...
                + exp(sim_param.compression_alg_const)) ./ sim_env.Data_k(k)} == exponential(1);
        end

		% C5b - Transmission time
		for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			>= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
        end

		% C5c - Processing time
        const_C5c = 1e2;
		% (sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k)) / const_C5c ...
        %     <= T_processing_k / const_C5c;
		(processing_freq_server_k)  ...
            >= (sim_env.Data_k .* sim_env.complexity_k) .* inv_pos(T_processing_k);
cvx_end


if cvx_status ~= "Solved"
    fprintf('CVX status is "%s"\n', cvx_status)
end

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

T_out = max(T_compression_k + T_transmission_k + T_processing_k);

result_leader = struct( ...
    'bandwidth_k', bandwidth_k, ...
    'rate_k', (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2), ...
    'compression_ratio_k', compression_ratio_k, ...
    'processing_freq_server_k', processing_freq_server_k, ...
    'T_compression_k', T_compression_k, ...
    'T_transmission_k', T_transmission_k, ...
    'T_processing_k', T_processing_k, ...
    'T_opt', T_out, ...
    'cvx_status', cvx_status ...
    );
end

