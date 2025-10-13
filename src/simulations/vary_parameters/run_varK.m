% Sweep number of sensors K and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures in results folders.
% 
% This script uses get_struct_new_K to efficiently adapt the simulation structure
% for different K values, preserving all settings and parameters while ensuring
% proper parameter distributions and spatial arrangements.

close all
clear

% Fix PRNG for reproducibility
rng(8, 'twister')

% Initial number of users/sensors and diversity scenario parameter
K_init = 2; % Starting value for K
div_scenario = 0.6;

% Build initial simulation structure and set simulation controls
sim_struct = get_complete_struct(K_init, div_scenario);
sim_struct.sim_setting.MC_max = 100; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-15; % min time step for stability


% Initialization for dual variable and optional scaling
sim_struct.sim_param.lambda_init_const = 0.05;

% Define sweep over number of sensors K
min_K = 4;
step_K = 16;
max_K = 256;
range_K = min_K:step_K:max_K;
variation_max = length(range_K);

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per K, per scheme)
% Note: We need to handle variable K sizes, so we'll use cell arrays
avg_T_over_K = cell(variation_max, num_schemes);
avg_distortion_over_K = cell(variation_max, num_schemes);
avg_utility_leader_over_K = cell(variation_max, num_schemes);
avg_iterations_over_K = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_K = cell(variation_max, num_schemes);
avg_procDT_over_K = cell(variation_max, num_schemes);

avg_T_comp_over_K = cell(variation_max, num_schemes);
avg_T_trans_over_K = cell(variation_max, num_schemes);
avg_T_proc_over_K = cell(variation_max, num_schemes);

%% iterate over the parameter
% Parallel loop over K values; for each K, run all baseline schemes.
parfor var_iter = 1:variation_max
    K_current = range_K(var_iter);
    
    fprintf('Started VarK: %d/%d (K=%d);\n', var_iter, variation_max, K_current)

    % Adapt simulation structure for current K using get_struct_new_K
    % This preserves all settings and parameters while updating K-dependent data
    % Note: Results across K will differ due to regenerated precomputed data; RNG is fixed at script start
    sim_struct_local = get_struct_new_K(sim_struct, K_current);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarK: iter = %.f/%.f, K = %d, schemes = %.f/%.f', ...
            var_iter, variation_max, K_current, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_K{var_iter, bs_iter} = mean(res_out.T_total_stackelberg);
        avg_distortion_over_K{var_iter, bs_iter} = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_K{var_iter, bs_iter} = mean(res_out.utility_leader_stackelberg);
        avg_iterations_over_K(var_iter, bs_iter) = res_out.avg_iterations;

        avg_compratio_over_K{var_iter, bs_iter} = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_K{var_iter, bs_iter} = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_K{var_iter, bs_iter} = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_K{var_iter, bs_iter} = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_K{var_iter, bs_iter} = mean(res_out.T_proc_stackelberg, 1);

        % Prevent figure sprawl inside parallel workers
        close all
        bs_index = bs_index + 1;
    end
end

%% Convert cell arrays to matrices for plotting
% Convert scalar results to matrices
avg_T_over_K_matrix = zeros(variation_max, num_schemes);
avg_distortion_over_K_matrix = zeros(variation_max, num_schemes);
avg_utility_leader_over_K_matrix = zeros(variation_max, num_schemes);
avg_iterations_over_K_matrix = zeros(variation_max, num_schemes);

for var_iter = 1:variation_max
    for bs_iter = calc_schemes
        avg_T_over_K_matrix(var_iter, bs_iter) = avg_T_over_K{var_iter, bs_iter};
        avg_distortion_over_K_matrix(var_iter, bs_iter) = avg_distortion_over_K{var_iter, bs_iter};
        avg_utility_leader_over_K_matrix(var_iter, bs_iter) = avg_utility_leader_over_K{var_iter, bs_iter};
        avg_iterations_over_K_matrix(var_iter, bs_iter) = avg_iterations_over_K(var_iter, bs_iter);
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

base_folder_name_K = 'var_K';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_K);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_K);
gen_output_folder(base_path_two)

legend_labels = added_legend;

map_plotting = [1 2 3 4 5]; % style index mapping
plot_order = [2 3 4 5 1]; % plotting order of series

% Use generic plotting helpers (styles are handled internally)

%% Plot the avg. leader cost over the number of sensors K
file_name_K = 'var_K';

fig_cost_over_K = figure(1);
fig_cost_over_K = plot_metrics_vs_param( ...
    range_K(:), ...
    avg_utility_leader_over_K_matrix(:, calc_schemes), ...
    legend_labels, ...
    "number of sensors $K$", ...
    "cost of the leader", ...
    'XScale', 'linear', ...
    'LegendLocation', 'southeast', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_cost_over_K);

save_figure(fig_cost_over_K, base_path, file_name_K)
save_figure_globecom_folder(fig_cost_over_K, base_path_two, file_name_K)

%% Plot the avg. compression ratio over the number of sensors K
file_name_compratio = 'var_K_compratio';

% Calculate average compression ratio across all sensors for each K
compratio_plot = zeros(variation_max, length(calc_schemes));
for var_iter = 1:variation_max
    for bs_iter = 1:length(calc_schemes)
        compratio_plot(var_iter, bs_iter) = mean(avg_compratio_over_K{var_iter, calc_schemes(bs_iter)});
    end
end

fig_compratio_over_K = figure(2);
fig_compratio_over_K = plot_metrics_vs_param( ...
    range_K(:), ...
    compratio_plot, ...
    legend_labels, ...
    "number of sensors $K$", ...
    "average compression ratio", ...
    'XScale', 'linear', ...
    'LegendLocation', 'southeast', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_compratio_over_K);

save_figure(fig_compratio_over_K, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_K, base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_K';

alpha = sim_struct.sim_param.scaling_time_distortion;
plot_id = 1;

fig_time_distortion_K = figure(3);
fig_time_distortion_K = plot_time_distortion_composite( ...
    range_K(:), ...
    avg_T_over_K_matrix(:, plot_id), ...
    avg_distortion_over_K_matrix(:, plot_id), ...
    alpha, ...
    "number of sensors $K$", ...
    'XScale', 'linear', ...
    'FigureHandle', fig_time_distortion_K);

save_figure(fig_time_distortion_K, base_path, file_name_distortion)

%% Plot the gain of proposed scheme vs baseline schemes (relative improvement)
file_name_gain = 'var_K_gain';

% Calculate relative improvement for utility leader (cost)
% improvement = (baseline - proposed) / baseline, using calc_schemes indexing
proposed_pos = 1;                 % position of proposed in calc_schemes
baseline_pos = [2, 3, 4, 5];      % positions of bs1, bs2, bs3, centr in calc_schemes

% Compute improvement curves using the matrix indexed by absolute scheme ids
% Map calc_schemes positions to absolute indices in list_schemes for data access
abs_indices = calc_schemes(baseline_pos);
prop_abs_idx = calc_schemes(proposed_pos);

gain_utility_leader = zeros(variation_max, length(baseline_pos));
for i = 1:length(baseline_pos)
    base_abs_idx = abs_indices(i);
    gain_utility_leader(:, i) = (avg_utility_leader_over_K_matrix(:, base_abs_idx) - ...
                                avg_utility_leader_over_K_matrix(:, prop_abs_idx)) ./ ...
                                avg_utility_leader_over_K_matrix(:, base_abs_idx);
end

% Legends for gain plot (directly by calc_schemes positions)
gain_legend_labels = legend_labels(baseline_pos);
for i = 1:length(gain_legend_labels)
    gain_legend_labels{i} = ['gain vs ' gain_legend_labels{i}];
end

fig_gain_over_K = figure(4);
fig_gain_over_K = plot_metrics_vs_param( ...
    range_K(:), ...
    gain_utility_leader, ...
    gain_legend_labels, ...
    "number of sensors $K$", ...
    "relative improvement of proposed scheme", ...
    'XScale', 'linear', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [2 3 4 5], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_gain_over_K);

save_figure(fig_gain_over_K, base_path, file_name_gain)
save_figure_globecom_folder(fig_gain_over_K, base_path_two, file_name_gain)

%% Plot the average number of iterations over K
file_name_iterations = 'var_K_iterations';

iter_schemes = [1, 2, 3, 4]; % ps, bs1, bs2, bs3
iter_legend_labels = legend_labels(iter_schemes);

fig_iterations_over_K = figure(5);
fig_iterations_over_K = plot_metrics_vs_param( ...
    range_K(:), ...
    avg_iterations_over_K_matrix(:, iter_schemes), ...
    iter_legend_labels, ...
    "number of sensors $K$", ...
    "average number of iterations", ...
    'XScale', 'linear', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [1 2 3 4], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_iterations_over_K);

save_figure(fig_iterations_over_K, base_path, file_name_iterations)
save_figure_globecom_folder(fig_iterations_over_K, base_path_two, file_name_iterations)

%% Save the workspace
% Figures and .mat saved under results/vary_parameters/var_K and results/plots_globecom/var_K for pub-ready plots
save(fullfile(base_path, [file_name_K, '.mat']))
