clear

K = 4;
rng(15, 'twister')
% Load the system structures
div_scenario = 0.1;

sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.L_max = 30;

sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k; % .* [0.2; 0.8; 1.2; 1.8];
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax; % .* [0.2; 0.8; 1.2; 1.8];
sim_struct.sim_param.B = sim_struct.sim_param.B;
sim_struct.sim_env.complexity_k = sim_struct.sim_env.complexity_k; % .* [0.2; 0.8; 1.2; 1.8];
sim_struct.sim_param.C_DT = sim_struct.sim_param.C_DT;

res_out = stackelberg_algorithm(sim_struct);

fprintf('Stackelberg Game:\n\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt/K);

fig_num = 1;
fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);
