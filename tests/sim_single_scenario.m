clear

K = 256;
% rng(56, 'twister')

% Load the system structures
div_scenario = 0.4;

sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.L_max = 70;

sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k; % .* [0.2; 0.8; 1.2; 1.8];
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax; % .* [0.2; 0.8; 1.2; 1.8];

sim_struct.sim_param.C_DT = sim_struct.sim_param.C_DT;
sim_struct.sim_param.B = sim_struct.sim_param.B * 1.8;

sim_struct = update_complexity_k_equal(sim_struct, 0.4 * 1e3);

sim_struct.baseline_mode = "bs1";
res_out = stackelberg_algorithm(sim_struct);

fprintf('Stackelberg Game:\n\tT_total(l = %d) = %f;\n', ...
    res_out.num_iteration, ...
    res_out.T_opt);

fig_num = 1;
fig_out = plot_se_difference(res_out.T_total_over_l, ...
    res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, ...
    res_out.num_iteration, fig_num);
