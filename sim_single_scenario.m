clear

K = 3;
% rng(2)

% Load the system structures
sim_struct = get_complete_struct(K);

sim_struct.sim_setting.L_max = 1e3 - 1;

sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k;
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax * 5;
sim_struct.sim_param.compression_alg_const = 5;
% sim_param.B = sim_param.B * 2 * 1e1;
sim_env.compression_freq_k = sim_struct.sim_env.compression_freq_k .* [0.25; 1.0; 1.75];
% sim_env.complexity_k = sim_env.complexity_k * 1e1;
% sim_param.C_DT = sim_param.C_DT ./ 1e2;


res_out = stackelberg_algorithm(sim_struct);

fprintf('Stackelberg Game:\n\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);

fig_num = 1;
fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);