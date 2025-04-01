clear

K = 4;

% rng(12, "twister")

% Load the system structures
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.t_step_min = 1e-13;

% sim_struct.baseline_mode = "bs3";
sim_struct.sim_env.compression_ratio_max_k = 12 * ones(K, 1);

res_out = stackelberg_algorithm(sim_struct);

fprintf('Stackelberg Game:\n\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt/K);

fig_num = 1;
fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);

file_name = 'convergence_stackelberg';
base_path = fullfile("results", "convergence");
gen_output_folder(base_path)

saveas(gcf, fullfile(base_path, [file_name, '.pn']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))


fig_num = 2;
fig_out_2 = plot_se_difference(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);


file_name = 'difference_stackelberg';

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))
