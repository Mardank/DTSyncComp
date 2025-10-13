% Sweep noise power spectral density N_0 and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures in results folders.
% 
% This script uses get_struct_new_N0 to efficiently adapt the simulation structure
% for different N_0 values, preserving all settings and parameters while updating
% only the noise power spectral density that affects channel calculations.

close all
clear

% Fix PRNG for reproducibility
rng(6, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 32; % Fixed number of users
div_scenario = 0.4;

% Build initial simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.MC_max = 5; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-12; % min time step for stability

% Initialization for dual variable and optional scaling
sim_struct.sim_param.lambda_init_const = 0.05;

% Update complexity baseline
sim_struct = update_complexity_k_equal(sim_struct, 0.4 * 1e3);

% Define sweep over noise power spectral density N_0
% Range from -120 dBm/Hz to -60 dBm/Hz (very low to high noise)
min_N0_dB = -110; % dBm/Hz
max_N0_dB = -70;  % dBm/Hz
num_points = 8;  % Number of points in the sweep
range_N0_dB = linspace(min_N0_dB, max_N0_dB, num_points);
range_N0_linear = db2pow(range_N0_dB) * 1e-3; % Convert to linear units (W/Hz)
variation_max = length(range_N0_linear);

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per N_0, per scheme)
avg_T_over_N0 = zeros(variation_max, num_schemes);
avg_distortion_over_N0 = zeros(variation_max, num_schemes);
avg_utility_leader_over_N0 = zeros(variation_max, num_schemes);
avg_iterations_over_N0 = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_N0 = zeros(variation_max, num_schemes, K);
avg_procDT_over_N0 = zeros(variation_max, num_schemes, K);

avg_T_comp_over_N0 = zeros(variation_max, num_schemes, K);
avg_T_trans_over_N0 = zeros(variation_max, num_schemes, K);
avg_T_proc_over_N0 = zeros(variation_max, num_schemes, K);

%% iterate over the parameter
% Parallel loop over N_0 values; for each N_0, run all baseline schemes.
parfor var_iter = 1:variation_max
    N_0_current = range_N0_linear(var_iter);
    N_0_current_dB = range_N0_dB(var_iter);
    
    fprintf('Started VarN0: %d/%d (N_0=%.1f dBm/Hz);\n', var_iter, variation_max, N_0_current_dB)

    % Adapt simulation structure for current N_0 using get_struct_new_N0
    % This preserves all settings and parameters while updating only N_0
    sim_struct_local = get_struct_new_N0(sim_struct, N_0_current);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarN0: iter = %.f/%.f, N_0 = %.1f dBm/Hz, schemes = %.f/%.f', ...
            var_iter, variation_max, N_0_current_dB, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_N0(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_N0(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_N0(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);
        avg_iterations_over_N0(var_iter, bs_iter) = res_out.avg_iterations;

        avg_compratio_over_N0(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_N0(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_N0(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_N0(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_N0(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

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

base_folder_name_N0 = 'var_N0';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_N0);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_N0);
gen_output_folder(base_path_two)

legend_labels = added_legend;

map_plotting = [1 2 3 4 5]; % style index mapping
plot_order = [2 3 4 5 1]; % plotting order of series

% Use generic plotting helpers (styles are handled internally)

%% Plot the avg. leader cost over the noise power spectral density N_0
file_name_N0 = 'var_N0';

fig_cost_over_N0 = figure(1);
fig_cost_over_N0 = plot_metrics_vs_param( ...
    range_N0_dB(:), ...
    avg_utility_leader_over_N0(:, calc_schemes), ...
    legend_labels, ...
    "noise power spectral density $N_0$ [dBm/Hz]", ...
    "cost of the leader", ...
    'XScale', 'linear', ...
    'YScale', 'log', ...
    'LegendLocation', 'southeast', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_cost_over_N0);

save_figure(fig_cost_over_N0, base_path, file_name_N0)
save_figure_globecom_folder(fig_cost_over_N0, base_path_two, file_name_N0)

%% Plot the avg. compression ratio over the noise power spectral density N_0
file_name_compratio = 'var_N0_compratio';

% Calculate average compression ratio across all sensors for each N_0
compratio_plot = zeros(variation_max, length(calc_schemes));
for var_iter = 1:variation_max
    for bs_iter = 1:length(calc_schemes)
        compratio_plot(var_iter, bs_iter) = mean(avg_compratio_over_N0(var_iter, calc_schemes(bs_iter), :));
    end
end

fig_compratio_over_N0 = figure(2);
fig_compratio_over_N0 = plot_metrics_vs_param( ...
    range_N0_dB(:), ...
    compratio_plot, ...
    legend_labels, ...
    "noise power spectral density $N_0$ [dBm/Hz]", ...
    "average compression ratio", ...
    'XScale', 'linear', ...
    'LegendLocation', 'southeast', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_compratio_over_N0);

save_figure(fig_compratio_over_N0, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_N0, base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_N0';

alpha = sim_struct.sim_param.scaling_time_distortion;
plot_id = 1;

fig_time_distortion_N0 = figure(3);
fig_time_distortion_N0 = plot_time_distortion_composite( ...
    range_N0_dB(:), ...
    avg_T_over_N0(:, plot_id), ...
    avg_distortion_over_N0(:, plot_id), ...
    alpha, ...
    "noise power spectral density $N_0$ [dBm/Hz]", ...
    'XScale', 'linear', ...
    'FigureHandle', fig_time_distortion_N0);

save_figure(fig_time_distortion_N0, base_path, file_name_distortion)

%% Plot the gain of proposed scheme vs baseline schemes (relative improvement)
file_name_gain = 'var_N0_gain';

% Calculate relative improvement for utility leader (cost)
% improvement = (baseline - proposed) / baseline
proposed_scheme_idx = 1; % Index of proposed scheme in calc_schemes
baseline_schemes_idx = [2, 3, 4, 5]; % Indices of baseline schemes in calc_schemes

gain_utility_leader = zeros(variation_max, length(baseline_schemes_idx));
for i = 1:length(baseline_schemes_idx)
    baseline_idx = baseline_schemes_idx(i);
    gain_utility_leader(:, i) = (avg_utility_leader_over_N0(:, baseline_idx) - ...
                                avg_utility_leader_over_N0(:, proposed_scheme_idx)) ./ ...
                                avg_utility_leader_over_N0(:, baseline_idx);
end

% Create legend for gain plot (excluding proposed scheme)
gain_legend_labels = legend_labels(baseline_schemes_idx);
for i = 1:length(gain_legend_labels)
    gain_legend_labels{i} = ['gain vs ' gain_legend_labels{i}];
end

fig_gain_over_N0 = figure(5);
fig_gain_over_N0 = plot_metrics_vs_param( ...
    range_N0_dB(:), ...
    gain_utility_leader, ...
    gain_legend_labels, ...
    "noise power spectral density $N_0$ [dBm/Hz]", ...
    "relative improvement of proposed scheme", ...
    'XScale', 'linear', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [2 3 4 5], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_gain_over_N0);

save_figure(fig_gain_over_N0, base_path, file_name_gain)
save_figure_globecom_folder(fig_gain_over_N0, base_path_two, file_name_gain)

%% Plot the average number of iterations over N_0
file_name_iterations = 'var_N0_iterations';

iter_schemes = [1, 2, 3, 4]; % ps, bs1, bs2, bs3
iter_legend_labels = legend_labels(iter_schemes);

fig_iterations_over_N0 = figure(6);
fig_iterations_over_N0 = plot_metrics_vs_param( ...
    range_N0_dB(:), ...
    avg_iterations_over_N0(:, iter_schemes), ...
    iter_legend_labels, ...
    "noise power spectral density $N_0$ [dBm/Hz]", ...
    "average number of iterations", ...
    'XScale', 'linear', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [1 2 3 4], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_iterations_over_N0);

save_figure(fig_iterations_over_N0, base_path, file_name_iterations)
save_figure_globecom_folder(fig_iterations_over_N0, base_path_two, file_name_iterations)

%% Additional plot: Transmission time vs N_0
file_name_transmission = 'var_transmission_time_N0';

% Calculate average transmission time across all sensors for each N_0
transmission_plot = zeros(variation_max, length(calc_schemes));
for var_iter = 1:variation_max
    for bs_iter = 1:length(calc_schemes)
        transmission_plot(var_iter, bs_iter) = mean(avg_T_trans_over_N0(var_iter, calc_schemes(bs_iter), :));
    end
end

fig_transmission_over_N0 = figure(4);
fig_transmission_over_N0 = plot_metrics_vs_param( ...
    range_N0_dB(:), ...
    transmission_plot, ...
    legend_labels, ...
    "noise power spectral density $N_0$ [dBm/Hz]", ...
    "average transmission time [s]", ...
    'XScale', 'linear', ...
    'LegendLocation', 'southeast', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_transmission_over_N0);

save_figure(fig_transmission_over_N0, base_path, file_name_transmission)
save_figure_globecom_folder(fig_transmission_over_N0, base_path_two, file_name_transmission)

%% Save the workspace
% Figures and .mat saved under results/vary_parameters/var_N0 and results/plots_globecom/var_N0 for pub-ready plots
save(fullfile(base_path, [file_name_N0, '.mat']))

fprintf('VarN0 simulation completed. Results saved to %s\n', base_path);
