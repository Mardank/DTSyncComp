% Sweep processing complexity c_k and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures in results folders.

close all
clear

% Fix PRNG for reproducibility
rng(4, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 96;
div_scenario = 0.6;

% Build simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 500; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-15; % min time step for stability

% Initialization for dual variable and optional scaling
% sim_struct.sim_param.scaling_time_distortion = 0.03;

% Define sweep over processing complexity c_k per user
variation_max = 16;
min_complexity = 1 * 1e2;
max_complexity = 1 * 1e4;
range_complexity = logspace(log10(min_complexity), log10(max_complexity), variation_max);

% Keep a copy of defaults (handy if you need to restore later)
default_P_kmax = sim_struct.sim_env.P_kmax;

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per complexity, per scheme)
avg_T_over_complexity_stackelberg = zeros(variation_max, num_schemes);
avg_distortion_over_complexity = zeros(variation_max, num_schemes);
avg_utility_leader_over_complexity = zeros(variation_max, num_schemes);
avg_iterations_over_complexity = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_complexity = zeros(variation_max, num_schemes, K);
avg_procDT_over_complexity = zeros(variation_max, num_schemes, K);

avg_T_comp_over_complexity = zeros(variation_max, num_schemes, K);
avg_T_trans_over_complexity = zeros(variation_max, num_schemes, K);
avg_T_proc_over_complexity = zeros(variation_max, num_schemes, K);


%% iterate over the parameter
% Parallel loop over complexity values; for each, run all baseline schemes.
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)

    % Set the transmit complexity
    sim_struct_local.sim_env.complexity_k = range_complexity(var_iter) * ones(K, 1);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarComp: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_complexity_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_complexity(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_complexity(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);
        avg_iterations_over_complexity(var_iter, bs_iter) = res_out.avg_iterations;

        avg_compratio_over_complexity(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_complexity(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_complexity(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_complexity(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_complexity(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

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

for schemes_iter = 1:6
    added_legend{schemes_iter} = cell2mat(legend_schemes(schemes_iter));
end

% Use LaTeX rendering for all plot elements
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

base_folder_name_complexity = 'var_complexity';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_complexity);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_complexity);
gen_output_folder(base_path_two)

legend_labels = added_legend(calc_schemes);

map_plotting = [1 2 3 4 5]; % style index mapping
plot_order = [2 3 4 5 1]; % plotting order of series

% Use generic plotting helpers (styles are handled internally)

%% Plot the avg. completion time over the transmit complexity 
file_name_complexity = 'var_complexity';

fig_T_over_complexity = figure(1);
fig_T_over_complexity = plot_metrics_vs_param( ...
    range_complexity(:), ...
    avg_utility_leader_over_complexity(:, calc_schemes), ...
    legend_labels, ...
    "complexity $c_k$", ...
    "cost of the leader", ...
    'XScale', 'log', ...
    'LegendLocation', 'northwest', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_T_over_complexity);

% Preserve prior y-limits behavior
ylim([5.75; ceil(max(max(avg_utility_leader_over_complexity(:, 1:4)))) - 1])

save_figure(fig_T_over_complexity, base_path, file_name_complexity)
save_figure_globecom_folder(fig_T_over_complexity, base_path_two, file_name_complexity)

%% Plot the avg. compression ratio over the transmit complexity 
file_name_compratio = 'var_complexity_compratio';

% Average across Monte Carlo runs (3rd dimension)
compratio_plot = mean(avg_compratio_over_complexity(:, calc_schemes, :), 3);

fig_compratio_over_complexity = figure(2);
fig_compratio_over_complexity = plot_metrics_vs_param( ...
    range_complexity(:), ...
    compratio_plot, ...
    legend_labels, ...
    "complexity $c_k$", ...
    "average compression ratio", ...
    'XScale', 'log', ...
    'LegendLocation', 'east', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_compratio_over_complexity);

save_figure(fig_compratio_over_complexity, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_complexity, base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_complexity';

alpha = sim_struct.sim_param.scaling_time_distortion;
plot_id = 1;

fig_time_distortion_complexity = figure(3);
fig_time_distortion_complexity = plot_time_distortion_composite( ...
    range_complexity(:), ...
    avg_T_over_complexity_stackelberg(:, plot_id), ...
    avg_distortion_over_complexity(:, plot_id), ...
    alpha, ...
    "complexity $c_k$", ...
    'XScale', 'log', ...
    'FigureHandle', fig_time_distortion_complexity);

save_figure(fig_time_distortion_complexity, base_path, file_name_distortion)

%% Plot the gain of proposed scheme vs baseline schemes (relative improvement)
file_name_gain = 'var_complexity_gain';

% Calculate relative improvement for utility leader (cost)
% improvement = (baseline - proposed) / baseline
proposed_scheme_idx = 1; % Index of proposed scheme in calc_schemes
baseline_schemes_idx = [2, 3, 4, 6]; % Indices of baseline schemes in calc_schemes

gain_utility_leader = zeros(variation_max, length(baseline_schemes_idx));
for i = 1:length(baseline_schemes_idx)
    baseline_idx = baseline_schemes_idx(i);
    gain_utility_leader(:, i) = (avg_utility_leader_over_complexity(:, baseline_idx) - ...
                                avg_utility_leader_over_complexity(:, proposed_scheme_idx)) ./ ...
                                avg_utility_leader_over_complexity(:, baseline_idx);
end

% Create legend for gain plot (excluding proposed scheme)
gain_legend_labels = added_legend(baseline_schemes_idx);
for i = 1:length(gain_legend_labels)
    gain_legend_labels{i} = ['gain vs ' gain_legend_labels{i}];
end

fig_gain_over_complexity = figure(4);
fig_gain_over_complexity = plot_metrics_vs_param( ...
    range_complexity(:), ...
    gain_utility_leader, ...
    gain_legend_labels, ...
    "complexity $c_k$", ...
    "relative improvement of proposed scheme", ...
    'XScale', 'log', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [2 3 4 5], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_gain_over_complexity);

save_figure(fig_gain_over_complexity, base_path, file_name_gain)
save_figure_globecom_folder(fig_gain_over_complexity, base_path_two, file_name_gain)

%% Plot the average number of iterations over complexity
file_name_iterations = 'var_complexity_iterations';

iter_schemes = [1, 2, 3, 4]; % ps, bs1, bs2, bs3
iter_legend_labels = added_legend(iter_schemes);

fig_iterations_over_complexity = figure(5);
fig_iterations_over_complexity = plot_metrics_vs_param( ...
    range_complexity(:), ...
    avg_iterations_over_complexity(:, iter_schemes), ...
    iter_legend_labels, ...
    "complexity $c_k$", ...
    "average number of iterations", ...
    'XScale', 'log', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [1 2 3 4], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_iterations_over_complexity);

save_figure(fig_iterations_over_complexity, base_path, file_name_iterations)
save_figure_globecom_folder(fig_iterations_over_complexity, base_path_two, file_name_iterations)

%% Save the workspace
save(fullfile(base_path, [file_name_complexity, '.mat']))
