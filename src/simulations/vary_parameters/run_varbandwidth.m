% Sweep bandwidth B and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures; saves are optional (commented).

close all
clear

% Fix PRNG for reproducibility of Monte Carlo experiments
rng(2, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 16;
div_scenario = 0.0;

% Build simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 5; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-12; % min time step for stability

% Default environment and parameters
sim_struct.sim_param.complexity_k_equal = 0.15 * 1e4;
sim_struct.sim_env = get_env_struct(K, sim_struct.sim_param);

% Weight of distortion term in combined objective plots
sim_struct.sim_param.scaling_time_distortion = 2;

% Define sweep over bandwidth B
variation_max = 16;
min_bandwidth = 100;
max_bandwidth = sim_struct.sim_param.B * 100;

% Log-spaced bandwidths to cover several orders of magnitude
range_bandwidth = logspace(log10(min_bandwidth), log10(max_bandwidth), variation_max);

% Keep a copy of defaults (handy if you need to restore later)
default_P_kmax = sim_struct.sim_env.P_kmax;

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per bandwidth, per scheme)
avg_T_over_bandwidth_stackelberg = zeros(variation_max, num_schemes);
avg_distortion_over_bandwidth = zeros(variation_max, num_schemes);
avg_utility_leader_over_bandwidth = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_procDT_over_bandwidth = zeros(variation_max, num_schemes, K);

avg_T_comp_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_T_trans_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_T_proc_over_bandwidth = zeros(variation_max, num_schemes, K);

%% iterate over the parameter
% Parallel loop over bandwidth values; for each B, run all baseline schemes.
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started VarBandwidth: %d/%d;\n', var_iter, variation_max)

    % Set the bandwidth
    sim_struct_local.sim_param.B = range_bandwidth(var_iter);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarBandwidth: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_bandwidth_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_bandwidth(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_bandwidth(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);

        avg_compratio_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

        % Prevent figure sprawl inside parallel workers
        close all
        bs_index = bs_index + 1;
    end

end

%% iterate over the parameter
% Prepare legend strings and plotting defaults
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

base_folder_name = 'var_bandwidth';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name);
gen_output_folder(base_path_two)

[color_lines, marker_lines, style_lines] = load_line_setting();

%% Plot the avg. completion time over the bandwidth
file_name = 'var_bandwidth';
plot_schemes = calc_schemes;

% Figure: leader's cost vs. bandwidth
fig_T_over_bandwidth = figure(1);
clf

% times_plot: [numBandwidths x numSchemes]
times_plot = avg_utility_leader_over_bandwidth(:, calc_schemes);

hold on
grid on
box on

h = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5]; % style index mapping

for lines_iter = 1:length(plot_schemes)
    h(lines_iter) = semilogy(range_bandwidth, times_plot(:, lines_iter), ...
        "Color", color_lines(lines_iter), ...
        "Marker", marker_lines(lines_iter), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(lines_iter), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_T_over_bandwidth, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

xlabel("bandwidth $B$ [Hz]")
ylabel("cost of the leader")

% B spans orders of magnitude; log-scale on x improves readability
xscale log
% yscale log 

% Optional export helpers
% save_figure(fig_T_over_bandwidth, base_path, file_name)
% save_figure_globecom_folder(fig_T_over_bandwidth, base_path_two, file_name)

%% Plot the avg. compression ratio over the bandwidth
file_name_compratio = 'var_bandwidth_compratio';

% Figure: average compression ratio vs. bandwidth
fig_compratio_over_bandwidth = figure(2);
clf
compratio_plot = [mean(avg_compratio_over_bandwidth(:, calc_schemes, :), 3)];

xlabel("bandwidth $B$ [Hz]")
ylabel("average compression ratio")

grid on
hold on
box on

% Suggested limits if you want consistent axes across runs
% ylim([0, ceil(max(avg_compratio_over_bandwidth(:)) * 10)/10])

h = gobjects(length(plot_schemes), 1);

fontsize(fig_compratio_over_bandwidth, scale=1.5)

for lines_iter = 1:length(plot_schemes)
    h(lines_iter) = plot(range_bandwidth, compratio_plot(:, lines_iter), ...
        'Color', color_lines(lines_iter), ...
        "Marker", marker_lines(lines_iter), ...
        'LineWidth', 1.5, ...
        "LineStyle", style_lines(lines_iter), ...
        'DisplayName', string(added_legend(lines_iter)));
end

lgd = legend(h, 'Location', 'best', 'FontSize', 14);
xscale log

% Optional export helpers
% save_figure(fig_compratio_over_bandwidth, base_path, file_name_compratio)
% save_figure_globecom_folder(fig_compratio_over_bandwidth, base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_bandwidth';

% Figure: combined metric components vs. bandwidth
fig_time_distortion_bandwidth = figure(3);
alpha = sim_struct.sim_param.scaling_time_distortion;

fontsize(fig_time_distortion_bandwidth, scale=1.5)

plot(range_bandwidth, ...
    [alpha .* avg_distortion_over_bandwidth(:, 1), ...
        avg_T_over_bandwidth_stackelberg(:, 1), ...
        avg_T_over_bandwidth_stackelberg(:, 1) + alpha .* avg_distortion_over_bandwidth(:, 1)]);
legend('distorion', 'completion time', 'time + distortion')

fontsize(fig_time_distortion_bandwidth, scale=1.2)

% Optional export helpers
% save_figure(fig_time_distortion_bandwidth, base_path, file_name_distortion)

%% Save the workspace
% save(fullfile(base_path, [file_name, '.mat']))
