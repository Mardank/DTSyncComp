clear

K = 4;

% Load the system structures
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 10;

num_scenarios = 4;
Y_beta = zeros(num_scenarios, K);
Y_time = zeros(1, K);
T_comp = zeros(num_scenarios, K);
T_trans = zeros(num_scenarios, K);
T_proc = zeros(num_scenarios, K);
T_stacked = zeros(K*num_scenarios, 3);

ratios_k = [0.2; 0.8; 1.2; 1.8];
var_iter = 1;

% Default scenario
fprintf('Variation: %d/%d;\n', var_iter, num_scenarios)
res_out_default = mc_evaluation(sim_struct);

mean_comp_ratio_default = mean(res_out_default.compression_ratio_stackelberg, 1);
Y_beta(var_iter, :) = mean_comp_ratio_default;
Y_time(var_iter) = mean(res_out_default.T_total_stackelberg);
T_comp(var_iter, :) = mean(res_out_default.T_comp_stackelberg, 1);
T_trans(var_iter, :) = mean(res_out_default.T_trans_stackelberg, 1);
T_proc(var_iter, :) = mean(res_out_default.T_proc_stackelberg, 1);
T_stacked((var_iter-1)*4+1:var_iter*4, :) = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';

% First variation scenario
var_iter = var_iter + 1;
fprintf('Variation: %d/%d;\n', var_iter, num_scenarios)
sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k .* ratios_k;

res_out_data_var = mc_evaluation(sim_struct);
mean_comp_ratio_var = mean(res_out_data_var.compression_ratio_stackelberg, 1);
Y_beta(var_iter, :) = mean_comp_ratio_var;
Y_time(var_iter) = mean(res_out_data_var.T_total_stackelberg);
T_comp(var_iter, :) = mean(res_out_data_var.T_comp_stackelberg, 1);
T_trans(var_iter, :) = mean(res_out_data_var.T_trans_stackelberg, 1);
T_proc(var_iter, :) = mean(res_out_data_var.T_proc_stackelberg, 1);
T_stacked((var_iter-1)*4+1:var_iter*4, :) = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';

% Second variation scenario
var_iter = var_iter + 1;
fprintf('Variation: %d/%d;\n', var_iter, num_scenarios)
sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k ./ ratios_k;
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax .*  ratios_k;

res_out_data_var_2 = mc_evaluation(sim_struct);
mean_comp_ratio_var_2 = mean(res_out_data_var_2.compression_ratio_stackelberg, 1);
Y_beta(var_iter, :) = mean_comp_ratio_var_2;
Y_time(var_iter) = mean(res_out_data_var_2.T_total_stackelberg);
T_comp(var_iter, :) = mean(res_out_data_var_2.T_comp_stackelberg, 1);
T_trans(var_iter, :) = mean(res_out_data_var_2.T_trans_stackelberg, 1);
T_proc(var_iter, :) = mean(res_out_data_var_2.T_proc_stackelberg, 1);
T_stacked((var_iter-1)*4+1:var_iter*4, :) = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';

% Second variation scenario
var_iter = var_iter + 1;
fprintf('Variation: %d/%d;\n', var_iter, num_scenarios)
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax ./ ratios_k;
sim_struct.sim_env.compression_freq_k = sim_struct.sim_env.compression_freq_k .*  ratios_k;

res_out_data_var_3 = mc_evaluation(sim_struct);
mean_comp_ratio_var_3 = mean(res_out_data_var_3.compression_ratio_stackelberg, 1);
Y_beta(4, :) = mean_comp_ratio_var_3;
Y_time(var_iter) = mean(res_out_data_var_3.T_total_stackelberg);
T_comp(var_iter, :) = mean(res_out_data_var_3.T_comp_stackelberg, 1);
T_trans(var_iter, :) = mean(res_out_data_var_3.T_trans_stackelberg, 1);
T_proc(var_iter, :) = mean(res_out_data_var_3.T_proc_stackelberg, 1);
T_stacked((var_iter-1)*4+1:var_iter*4, :) = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';

%% Generate Plots
base_path = fullfile("results", "scenario_barplot");
gen_output_folder(base_path)

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');
set(groot, 'DefaultAxesFontSize', 12)

text_barplot = {'Default','$D_k$','$p_k$', '$f^S_k$'};
X = categorical(text_barplot);
X = reordercats(X,text_barplot);

fig_beta_plot = plot_comp_barplot(X, Y_beta, base_path);
figure_time_plot = plot_time_barplot(X, Y_time, base_path);
figure_individual_plot = plot_individual_time_barplot( ...
    text_barplot, T_stacked, base_path, K);

% close all
save(fullfile(base_path, 'variation_diversity.mat'))