% Sweep DT server computing frequency C_DT and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures; saves are optional (commented).

close all
clear

% Fix PRNG for reproducibility of Monte Carlo experiments
rng(7, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 96;
div_scenario = 0.6;

% Build simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 5; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-15; % min time step for stability

% Default environment and parameters
sim_struct.sim_env = get_env_struct(K, sim_struct.sim_param);

% Weight of distortion term in combined objective plots
sim_struct.sim_param.scaling_time_distortion = 2;

% Define sweep over DT server computing frequency C_DT
variation_max = 8;
min_CDT = 1 * 1e6;  % 10 MHz
max_CDT = sim_struct.sim_param.C_DT * 8;  % 8x default value

% Log-spaced computing frequencies to cover several orders of magnitude
range_CDT = logspace(log10(min_CDT), log10(max_CDT), variation_max);

% Keep a copy of defaults (handy if you need to restore later)
default_P_kmax = sim_struct.sim_env.P_kmax;
default_CDT = sim_struct.sim_param.C_DT;

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per C_DT, per scheme)
avg_T_over_CDT_stackelberg = zeros(variation_max, num_schemes);
avg_distortion_over_CDT = zeros(variation_max, num_schemes);
avg_utility_leader_over_CDT = zeros(variation_max, num_schemes);
avg_iterations_over_CDT = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_CDT = zeros(variation_max, num_schemes, K);
avg_procDT_over_CDT = zeros(variation_max, num_schemes, K);

avg_T_comp_over_CDT = zeros(variation_max, num_schemes, K);
avg_T_trans_over_CDT = zeros(variation_max, num_schemes, K);
avg_T_proc_over_CDT = zeros(variation_max, num_schemes, K);

%% iterate over the parameter
% Parallel loop over C_DT values; for each C_DT, run all baseline schemes.
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started VarCDT: %d/%d (C_DT=%.2e Hz);\n', var_iter, variation_max, range_CDT(var_iter))

    % Set the DT server computing frequency
    sim_struct_local.sim_param.C_DT = range_CDT(var_iter);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarCDT: iter = %.f/%.f, C_DT = %.2e Hz, schemes = %.f/%.f', ...
            var_iter, variation_max, range_CDT(var_iter), bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_CDT_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_CDT(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_CDT(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);
        avg_iterations_over_CDT(var_iter, bs_iter) = res_out.avg_iterations;

        avg_compratio_over_CDT(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_CDT(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_CDT(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_CDT(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_CDT(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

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

base_folder_name_CDT = 'var_CDT';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_CDT);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_CDT);
gen_output_folder(base_path_two)

legend_labels = added_legend(calc_schemes);

map_plotting = [1 2 3 4 5]; % style index mapping
plot_order = [2 3 4 5 1]; % plotting order of series

% Use generic plotting helpers (styles are handled internally)

%% Plot the avg. completion time over the DT server computing frequency 
file_name_CDT = 'var_CDT';

fig_T_over_CDT = figure(1);
fig_T_over_CDT = plot_metrics_vs_param( ...
    range_CDT(:), ...
    avg_utility_leader_over_CDT(:, calc_schemes), ...
    legend_labels, ...
    "DT server computing frequency $C^\mathrm{DT}$ [Hz]", ...
    "cost of the leader", ...
    'XScale', 'log', ...
    'LegendLocation', 'northeast', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_T_over_CDT);

save_figure(fig_T_over_CDT, base_path, file_name_CDT)
save_figure_globecom_folder(fig_T_over_CDT, base_path_two, file_name_CDT)

%% Plot the avg. compression ratio over the DT server computing frequency 
file_name_compratio = 'var_CDT_compratio';

% Average across Monte Carlo runs (3rd dimension)
compratio_plot = mean(avg_compratio_over_CDT(:, calc_schemes, :), 3);

fig_compratio_over_CDT = figure(2);
fig_compratio_over_CDT = plot_metrics_vs_param( ...
    range_CDT(:), ...
    compratio_plot, ...
    legend_labels, ...
    "DT server computing frequency $C^\mathrm{DT}$ [Hz]", ...
    "average compression ratio", ...
    'XScale', 'log', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', map_plotting, ...
    'PlotOrder', plot_order, ...
    'FigureHandle', fig_compratio_over_CDT);

save_figure(fig_compratio_over_CDT, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_CDT, base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_CDT';

alpha = sim_struct.sim_param.scaling_time_distortion;
plot_id = 1;

fig_time_distortion_CDT = figure(3);
fig_time_distortion_CDT = plot_time_distortion_composite( ...
    range_CDT(:), ...
    avg_T_over_CDT_stackelberg(:, plot_id), ...
    avg_distortion_over_CDT(:, plot_id), ...
    alpha, ...
    "DT server computing frequency $C^\mathrm{DT}$ [Hz]", ...
    'XScale', 'log', ...
    'FigureHandle', fig_time_distortion_CDT);

save_figure(fig_time_distortion_CDT, base_path, file_name_distortion)

%% Plot the gain of proposed scheme vs baseline schemes (relative improvement)
file_name_gain = 'var_CDT_gain';

% Calculate relative improvement for utility leader (cost)
% improvement = (baseline - proposed) / baseline
proposed_scheme_idx = 1; % Index of proposed scheme in calc_schemes
baseline_schemes_idx = [2, 3, 4, 6]; % Indices of baseline schemes in calc_schemes

gain_utility_leader = zeros(variation_max, length(baseline_schemes_idx));
for i = 1:length(baseline_schemes_idx)
    baseline_idx = baseline_schemes_idx(i);
    gain_utility_leader(:, i) = (avg_utility_leader_over_CDT(:, baseline_idx) - ...
                                avg_utility_leader_over_CDT(:, proposed_scheme_idx)) ./ ...
                                avg_utility_leader_over_CDT(:, baseline_idx);
end

% Create legend for gain plot (excluding proposed scheme)
gain_legend_labels = added_legend(baseline_schemes_idx);
for i = 1:length(gain_legend_labels)
    gain_legend_labels{i} = ['gain vs ' gain_legend_labels{i}];
end

fig_gain_over_CDT = figure(4);
fig_gain_over_CDT = plot_metrics_vs_param( ...
    range_CDT(:), ...
    gain_utility_leader, ...
    gain_legend_labels, ...
    "DT server computing frequency $C^\mathrm{DT}$ [Hz]", ...
    "relative improvement of proposed scheme", ...
    'XScale', 'log', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [2 3 4 5], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_gain_over_CDT);

save_figure(fig_gain_over_CDT, base_path, file_name_gain)
save_figure_globecom_folder(fig_gain_over_CDT, base_path_two, file_name_gain)

%% Plot the average number of iterations over C_DT
file_name_iterations = 'var_CDT_iterations';

iter_schemes = [1, 2, 3, 4]; % ps, bs1, bs2, bs3
iter_legend_labels = added_legend(iter_schemes);

fig_iterations_over_CDT = figure(5);
fig_iterations_over_CDT = plot_metrics_vs_param( ...
    range_CDT(:), ...
    avg_iterations_over_CDT(:, iter_schemes), ...
    iter_legend_labels, ...
    "DT server computing frequency $C^\mathrm{DT}$ [Hz]", ...
    "average number of iterations", ...
    'XScale', 'log', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [1 2 3 4], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_iterations_over_CDT);

save_figure(fig_iterations_over_CDT, base_path, file_name_iterations)
save_figure_globecom_folder(fig_iterations_over_CDT, base_path_two, file_name_iterations)


%% Save the workspace
save(fullfile(base_path, [file_name_CDT, '.mat']))

fprintf('VarCDT simulation completed. Results saved to %s\n', base_path);
