clear

K = 4;
% rng(6)

% Load the system structures
sim_struct = get_complete_struct(K);

sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k .* (0.01 + rand(K,1)*1.98);
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax * 5;
sim_struct.sim_param.compression_alg_const = 5;
sim_struct.sim_param.B = sim_struct.sim_param.B / 1e2;
sim_struct.sim_env.compression_freq_k = sim_struct.sim_env.compression_freq_k;
sim_struct.sim_env.complexity_k = sim_struct.sim_env.complexity_k .* (0.01 + rand(K,1)*1.98);
sim_struct.sim_param.C_DT = sim_struct.sim_param.C_DT ./ 1e2;

sim_struct.sim_setting.minmax_objective = true;

res_out = stackelberg_algorithm(sim_struct);

fprintf('Stackelberg Game:\n\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt/K);

fig_num = 1;
fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);

if sim_struct.sim_setting.minmax_objective
    res_alg_centralized = centralized_problem_minmax(sim_struct);
else 
    res_alg_centralized = centralized_problem_minsum(sim_struct);
end

fprintf('Centralized:\n\tT_total = %f;\n', res_alg_centralized.T_opt/K);