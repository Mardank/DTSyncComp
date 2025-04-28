clear

rng(5, "twister")

K = 4;
div_scenario = 0.6;

% Load the system structures
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.MC_max = 1;
sim_struct.sim_setting.t_step_min = 1e-12;
sim_struct.sim_setting.L_max = 70;
sim_struct.sim_param.lambda_init_const = 5;

[sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, 1);

sim_struct.baseline_mode = "bs1";
% sim_struct.sim_env.complexity_k = 50 * ones(K, 1);
% sim_struct.sim_param.B = 1.5 * 1e3;

res_out = stackelberg_algorithm(sim_struct);

fprintf('Stackelberg Game:\n\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt/K);

fig_num = 4;
fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);

file_name = 'convergence_stackelberg';
base_path = fullfile("results", "convergence");
gen_output_folder(base_path)

saveas(gcf, fullfile(base_path, [file_name, '.pn']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))


fig_num = 5;
fig_out_2 = plot_se_difference(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);


file_name = 'difference_stackelberg';

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))
