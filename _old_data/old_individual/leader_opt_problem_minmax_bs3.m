function result_leader = leader_opt_problem_minmax_bs3(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

K = sim_struct.K;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

c_k = get_c_k(sim_struct);

%% === Compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_struct);

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

bandwidth_k = ones(K, 1) * sim_param.B/K;

rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);

processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_precision medium
    cvx_quiet true

	% === Optimization Variables ===
    variable T_total nonnegative;
    

	% === Objective Function ===
	minimize(T_total)

	% === Optimization Constraints ===
	subject to
        T_total >= T_compression_k + T_transmission_k + T_processing_k;
cvx_end

if cvx_status ~= "Solved"
    fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
end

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

