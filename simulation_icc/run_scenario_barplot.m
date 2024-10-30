clear

K = 4;

% Load the system structures
sim_struct = get_complete_struct(K);


num_scenarios = 3;

% Default scenario
res_out_default = mc_evaluation(sim_struct);
mean_comp_ratio_default = mean(res_out_default.compression_ratio_stackelberg, 1);

% First variation scenario
sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k .* [0.2; 0.8; 1.2; 1.8];
res_out_data_var = mc_evaluation(sim_struct);
mean_comp_ratio_var = mean(res_out_data_var.compression_ratio_stackelberg, 1);

% Scend variation scenario
sim_struct.sim_env.P_kmax = sim_struct.sim_env.P_kmax .* [1.8,1.2,0.8,0.2];
sim_struct.sim_env.complexity_k = sim_struct.sim_env.complexity_k .* [0.2; 0.8; 1.2; 1.8];
res_out_data_var_2 = mc_evaluation(sim_struct);
mean_comp_ratio_var_2 = mean(res_out_data_var_2.compression_ratio_stackelberg, 1);

Y = [mean_comp_ratio_default; mean_comp_ratio_var; mean_comp_ratio_var_2];

fig_plot = figure(1);

text_barplot = {'Default','Scenario 1','Scenario 2'};
X = categorical(text_barplot);
bar(X,Y)

grid on
ylim([1 2.5])
legend('\beta_1', '\beta_2', '\beta_3', '\beta_4')
colororder('reef')
ylabel('Compression ratio \beta_k')
title('Compression ratio \beta_k for different scenarios')

base_path = fullfile("compression-stackelberg", "results", "scenario_barplot");
gen_output_folder(base_path)

saveas(gcf, fullfile(folder_name, 'scenario_barplot.png'))
saveas(gcf, fullfile(folder_name, 'scenario_barplot'), 'epsc')
savefig(fullfile(folder_name, 'scenario_barplot'))
