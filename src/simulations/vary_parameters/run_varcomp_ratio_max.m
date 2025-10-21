% Sweep maximum compression ratio beta^max and evaluate metrics across
% baseline schemes. Produces result arrays and plotting figures.

close all
clear

% Fix PRNG for reproducibility
rng(2, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 96;
div_scenario = 0.6;

% Build simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 500; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-12; % min time step for stability

% Initialization for dual variable and optional scaling
sim_struct.sim_param.lambda_init_const = 0.05;
% sim_struct.sim_param.lambda_init_const = 0.5;

% max compression ratio range 
variation_max = 24;
min_compratio = 1;
max_compratio = 24;
range_compratio_max = linspace(min_compratio, max_compratio, variation_max);

% include additional points of interest for better curve resolution
range_compratio_max = sort([range_compratio_max, 1.125, 1.25, 1.375, 1.5, 1.75, 2.5]);
variation_max = length(range_compratio_max);

default_compratio_max_k = sim_struct.sim_env.compression_ratio_max_k;

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 5, 6];

% Create result range over variation and schemes
avg_T_over_compratio_max = zeros(variation_max, num_schemes);
avg_distortion_over_compratio_max = zeros(variation_max, num_schemes);
avg_utility_leader_over_compratio_max = zeros(variation_max, num_schemes);
avg_iterations_over_compratio_max = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_compratio_max = zeros(variation_max, num_schemes, K);
avg_procDT_over_compratio_max = zeros(variation_max, num_schemes, K);

avg_T_comp_over_compratio_max = zeros(variation_max, num_schemes, K);
avg_T_trans_over_compratio_max = zeros(variation_max, num_schemes, K);
avg_T_proc_over_compratio_max = zeros(variation_max, num_schemes, K);

%% iterate over the parameter
% Parallel loop over beta^max values; for each value, run all baseline schemes.
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)

    % Set the maximum compression ratio
    sim_struct_local.sim_env.compression_ratio_max_k = range_compratio_max(var_iter) * ones(K, 1);

    % Vary over the baeline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarBeta: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));
        
        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_compratio_max(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_compratio_max(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_compratio_max(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);
        avg_iterations_over_compratio_max(var_iter, bs_iter) = res_out.avg_iterations;

        avg_compratio_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);
    
        % Prevent figure sprawl inside parallel workers
        close all
        bs_index = bs_index + 1;
    end
end

%% Init plotting phase
% Prepare legend strings and defaults for plotting
legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', ...
                  'fixed $f_k^\mathrm{DT}$ and $b_k$', 'no compression $(\beta_k = 1)$', 'centralized solution'};
added_legend = cell(1, length(calc_schemes));

for schemes_iter = 1:length(calc_schemes)
    added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end

% Use LaTeX rendering for all plot elements
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

base_folder_name_compratio_max = 'var_compratio_max';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_compratio_max);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", "var_max_compratio");
gen_output_folder(base_path_two)

legend_labels = added_legend;

map_plotting = [1 2 3 4 6 5]; % style index mapping
plot_order = [2 4 5 6 1 3]; % plotting order of series

% Use generic plotting helpers (styles are handled internally)

%% Plot the avg. cost of the leader over the max compratio 
file_name_compratio_max = 'var_compratio_max';

fig_T_over_compratio_max = figure(1);
fig_T_over_compratio_max = plot_metrics_vs_param( ...
    range_compratio_max(:), ...
    avg_utility_leader_over_compratio_max(:, calc_schemes), ...
    legend_labels, ...
    "max compression ratio $\beta^\mathrm{max}$", ...
    "cost of the leader", ...
    'XScale', 'linear', ...
    'LegendLocation', 'east', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_T_over_compratio_max);

save_figure(fig_T_over_compratio_max, base_path, file_name_compratio_max)
save_figure_globecom_folder(fig_T_over_compratio_max, base_path_two, file_name_compratio_max)

%% Plot the avg. compression ratio over the max compratio 
file_name_compratio = 'var_compratio_max_compratio';

% Average across Monte Carlo runs (3rd dimension)
compratio_plot = mean(avg_compratio_over_compratio_max(:, calc_schemes, :), 3);

fig_compratio_over_compratio_max = figure(2);
fig_compratio_over_compratio_max = plot_metrics_vs_param( ...
    range_compratio_max(:), ...
    compratio_plot, ...
    legend_labels, ...
    "max compression ratio $\beta^\mathrm{max}$", ...
    "average compression ratio", ...
    'XScale', 'linear', ...
    'LegendLocation', 'east', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_compratio_over_compratio_max);

save_figure(fig_compratio_over_compratio_max, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_compratio_max, base_path_two, file_name_compratio)

%% Completion time versus distortion two sided
% file_name_distortion_twosided = 'var_time_distortion_two_sided';
% 
% plot_id = 1;
% 
% fig_time_distortion_twosided = figure(3);
% fig_time_distortion_twosided = plot_time_distortion_dual_axis( ...
%     range_compratio_max(:), ...
%     avg_T_over_compratio_max(:, plot_id), ...
%     avg_distortion_over_compratio_max(:, plot_id), ...
%     "max compression ratio $\beta^\mathrm{max}$", ...
%     'FigureHandle', fig_time_distortion_twosided);
% 
% fig_time_distortion_twosided.Position(3:4) = [560 280];
% 
% save_figure(fig_time_distortion_twosided, base_path, file_name_distortion_twosided)
% save_figure_globecom_folder(fig_time_distortion_twosided, base_path_two, file_name_distortion_twosided)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_max_compratio';

alpha = sim_struct.sim_param.scaling_time_distortion;
plot_id = 1;

fig_time_distortion_max_compratio = figure(4);
fig_time_distortion_max_compratio = plot_time_distortion_composite( ...
    range_compratio_max(:), ...
    avg_T_over_compratio_max(:, plot_id), ...
    avg_distortion_over_compratio_max(:, plot_id), ...
    alpha, ...
    "max compression ratio $\beta^\mathrm{max}$", ...
    'XScale', 'linear', ...
    'FigureHandle', fig_time_distortion_max_compratio);

save_figure(fig_time_distortion_max_compratio, base_path, file_name_distortion)

%% Plot the gain of proposed scheme vs baseline schemes (relative improvement)
file_name_gain = 'var_compratio_max_gain';

% Calculate relative improvement for utility leader (cost)
% improvement = (baseline - proposed) / baseline
proposed_scheme_idx = 1; % Index of proposed scheme in calc_schemes
baseline_schemes_idx = [2, 3, 4, 5]; % Indices of baseline schemes in calc_schemes (no centr in this sweep)

gain_utility_leader = zeros(variation_max, length(baseline_schemes_idx));
for i = 1:length(baseline_schemes_idx)
    baseline_idx = baseline_schemes_idx(i);
    gain_utility_leader(:, i) = (avg_utility_leader_over_compratio_max(:, baseline_idx) - ...
                                avg_utility_leader_over_compratio_max(:, proposed_scheme_idx)) ./ ...
                                avg_utility_leader_over_compratio_max(:, baseline_idx);
end

% Create legend for gain plot (excluding proposed scheme)
gain_legend_labels = legend_labels(baseline_schemes_idx);
for i = 1:length(gain_legend_labels)
    gain_legend_labels{i} = ['gain vs ' gain_legend_labels{i}];
end

fig_gain_over_compratio_max = figure(5);
fig_gain_over_compratio_max = plot_metrics_vs_param( ...
    range_compratio_max(:), ...
    gain_utility_leader, ...
    gain_legend_labels, ...
    "max compression ratio $\beta^\mathrm{max}$", ...
    "relative improvement of proposed scheme", ...
    'XScale', 'linear', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [2 3 4 5], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_gain_over_compratio_max);

save_figure(fig_gain_over_compratio_max, base_path, file_name_gain)
save_figure_globecom_folder(fig_gain_over_compratio_max, base_path_two, file_name_gain)

%% Save the workspace 
save(fullfile(base_path, [file_name_compratio_max, '.mat']))