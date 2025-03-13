clear
close all

K = 4;
rng(2, 'twister')

% Load the system structures
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 500;

num_scenarios = 4;
Y_beta = zeros(num_scenarios, K);
Y_time = zeros(1, K);
T_comp = zeros(num_scenarios, K);
T_trans = zeros(num_scenarios, K);
T_proc = zeros(num_scenarios, K);
T_stacked = zeros(K*num_scenarios, 3);

ratios_k = [0.25; 0.75; 1.25; 1.75];

% Iterate over the scenarios
parfor var_iter = 1:num_scenarios
    sim_struct_local = sim_struct;
    sim_struct_local.status_string = sprintf('Barplot: schemes = %.f/%.f', ...
                var_iter, num_scenarios);
    
    if var_iter == 2
        sim_struct_local.sim_env.Data_k = sim_struct_local.sim_env.Data_k .* ratios_k;
    elseif var_iter == 3
        sim_struct_local.sim_env.P_kmax = sim_struct_local.sim_env.P_kmax .*  ratios_k;
    elseif var_iter == 4
        sim_struct_local.sim_env.compression_freq_k = sim_struct_local.sim_env.compression_freq_k .*  ratios_k;
    end
    
    res_out_default = mc_evaluation(sim_struct_local);
    
    mean_comp_ratio_default = mean(res_out_default.compression_ratio_stackelberg, 1);
    Y_beta(var_iter, :) = mean_comp_ratio_default;
    Y_time(var_iter) = mean(res_out_default.T_total_stackelberg);
    T_comp(var_iter, :) = mean(res_out_default.T_comp_stackelberg, 1);
    T_trans(var_iter, :) = mean(res_out_default.T_trans_stackelberg, 1);
    T_proc(var_iter, :) = mean(res_out_default.T_proc_stackelberg, 1);
end

for var_iter = 1:num_scenarios
    T_stacked((var_iter-1)*4+1:var_iter*4, :) ...
        = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';
end

%% Generate Plots
base_path = fullfile("results_centr", "scenario_barplot");
gen_output_folder(base_path)

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();
set(groot, 'DefaultAxesFontSize', 12)

text_barplot = {'Default','$D_k$','$p_k$', '$f^S_k$'};
X = categorical(text_barplot);
X = reordercats(X,text_barplot);

fig_beta_plot = plot_comp_barplot(X, Y_beta, base_path);
figure_time_plot = plot_time_barplot(X, Y_time, base_path);
figure_individual_plot = plot_individual_time_barplot( ...
    text_barplot, T_stacked, base_path, K);
% plot_single_individual_time(T_stacked, X, Y_beta, fullfile(base_path, "slides_meeting"), K)

% close all
%% Save the workspace 
save(fullfile(base_path, ['scenario_barplot', '.mat']))