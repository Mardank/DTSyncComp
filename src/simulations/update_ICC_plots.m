% Reset figures and workspace for a clean plotting run
close all
clear

% Use LaTeX for axes, text, and legend to get publication-quality rendering
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

%% Plot the avg. completion time over the transmit power 
% Load precomputed results for a sweep over transmit power and visualize the
% leader's cost as well as the average compression ratio across schemes.
file_name_power = 'var_power';
plot_schemes = [1, 2, 3, 4];

% Input: where to load .mat results; Output: where to save final figures
base_path = fullfile("results", "vary_parameters", file_name_power);
base_path_out = fullfile("results", "plots_globecom", file_name_power);

% Expects variables such as range_power, calc_schemes, added_legend, and
% avg_utility_leader_over_power, avg_compratio_over_power
load(fullfile(base_path, [file_name_power, '_250.mat']))
close all

% Figure 1: leader's cost over transmit power
fig_T_over_power = figure(1);

% Matrix [numPowers x numSchemes]: cost of the leader
times_plot = [avg_utility_leader_over_power(:, calc_schemes)];

hold on
grid on
box on

% Preallocate line handles and map scheme indices to style indices
h = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5];

% Load consistent color/marker/linestyle settings used across all figures
[color_lines, marker_lines, style_lines] = load_line_setting();
for lines_iter = plot_schemes
    h(lines_iter) = semilogy(range_power, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_T_over_power, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

xlabel("transmit power $p_k$ [W]")
ylabel("cost of the leader")
% Log-scale helps show variations across multiple orders of magnitude in power
yscale log 

% If data can approach zero, consider guarding the lower bound for log-scale
ylim([floor(min(min(times_plot(:, plot_schemes)))), 120])

% Save plot (vector + raster formats) into the Globecom plots folder
% save_figure(fig_T_over_power, base_path, file_name_power)
save_figure_globecom_folder(fig_T_over_power, base_path_out, file_name_power)

%% Plot the avg. compression ratio over the transmit power 
% Average the compression ratio across Monte Carlo iterations (3rd dimension)
file_name_compratio = 'var_power_compratio';

% Figure 2: average compression ratio over transmit power
fig_compratio_over_power = figure(2);

% [numPowers x numSchemes] after averaging along the 3rd dimension
compratio_plot = [mean(avg_compratio_over_power(:, calc_schemes, :), 3)];

xlabel("transmit power $p_k$ [W]")
ylabel("average compression ratio")

grid on
hold on
box on


h = gobjects(length(plot_schemes), 1);

for lines_iter = plot_schemes
    h(lines_iter) = plot(range_power, compratio_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_compratio_over_power, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

% Dynamic y-limits to cover the full range across selected schemes
ylim([floor(min(min(compratio_plot(:, plot_schemes)))), ...
    ceil(max(max(compratio_plot(:, plot_schemes))))-1])

% Save average compression ratio over power
% save_figure(fig_compratio_over_power, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_power, base_path_out, file_name_compratio)

%% Load var_compratio_max results
% Start a new set of plots for sweeps over the maximum allowed compression ratio.
clear
close all

%% Plot the avg. completion time over the max compratio
% Load results and show leader's cost as a function of the max compression ratio.
file_name_compratio_max = 'var_compratio_max';

% Input and output directories for this parameter sweep
base_path = fullfile("results", "vary_parameters", file_name_compratio_max);
base_path_out = fullfile("results", "plots_globecom", "var_max_compratio");

% Expects variables like range_compratio_max and avg_utility_leader_over_compratio_max
load(fullfile(base_path, [file_name_compratio_max, '_250.mat']))
close all

% Matrix [numBetaMax x numSchemes] with leader cost values
times_plot = avg_utility_leader_over_compratio_max(:, calc_schemes);

% Figure: leader's cost vs. max compression ratio
fig_T_over_compratio_max = figure();

hold on
grid on
box on

h = gobjects(length(calc_schemes), 1);
map_plotting = [1 2 3 4 6 5];

[color_lines, marker_lines, style_lines] = load_line_setting();
for lines_iter = 1:length(calc_schemes)
    h(lines_iter) = plot(range_compratio_max, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(calc_schemes(lines_iter))), ...
        "Marker", marker_lines(map_plotting(calc_schemes(lines_iter))), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(calc_schemes(lines_iter))), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_T_over_compratio_max, scale=1.5)

legend(h, 'Location', 'southeast', 'FontSize', 14);

% Optional: constrain y-limits if you want to align across figures
% ylim([floor(min(min(times_plot(:, plot_schemes)))), ...
%     ceil(max(max(times_plot(:, plot_schemes))))])

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("cost of the leader")

% Save leader's cost vs. max compression ratio
% save_figure(fig_T_over_compratio_max, base_path, file_name_compratio_max)
save_figure_globecom_folder(fig_T_over_compratio_max, base_path_out, file_name_compratio_max)

%% Plot the avg. compression ratio over the max compratio
% Show how the achieved average compression ratio changes with the constraint.
file_name_compratio = 'var_compratio_max_compratio';

% Figure: average compression ratio vs. max compression ratio
fig_compratio_over_compratio_max = figure(2);

% Average compression ratios across MC runs (3rd dimension)
compratio_plot = [mean(avg_compratio_over_compratio_max(:, calc_schemes, :), 3)];

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("average compression ratio")

grid on
hold on
box on

% Start y-range at zero and extend to cover the maximum observed value
ylim([0, ceil(max(avg_compratio_over_compratio_max(:)))])

h = gobjects(length(calc_schemes), 1);

for lines_iter = 1:length(calc_schemes)
    h(lines_iter) = plot(range_compratio_max, compratio_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(calc_schemes(lines_iter))), ...
        "Marker", marker_lines(map_plotting(calc_schemes(lines_iter))), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(calc_schemes(lines_iter))), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_compratio_over_compratio_max, scale=1.5)

lgd = legend(h, 'Location', 'southeast', 'FontSize', 14);
% Slight upward shift to avoid overlap with plotted lines
lgd.Position(2) = lgd.Position(2) + 0.05;

% Save average compression ratio vs. max compression ratio
% save_figure(fig_compratio_over_compratio_max, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_compratio_max, base_path_out, file_name_compratio)

%% Completion time versus distortion two sided
% Two-axis plot: left axis shows completion time, right axis shows distortion.
file_name_distortion_twosided = 'var_time_distortion_two_sided';

% Figure: completion time and distortion vs. max compression ratio
fig_time_distortion_twosided = figure(3);

grid on
hold on
box on

plot_id = 1; % scheme index to highlight in this two-axis plot
h = gobjects(2, 1);

xlabel("max compression ratio $\beta^\mathrm{max}$")

% Left axis: completion time
yyaxis left
h(1) = plot(range_compratio_max, avg_T_over_compratio_max(:, plot_id), ...
    "Marker", marker_lines(map_plotting(calc_schemes(plot_id))), ...
    "LineWidth", 1.25, ...
    "LineStyle", style_lines(map_plotting(calc_schemes(plot_id))), ...
    "DisplayName", "$\max_{k}T_k^\mathrm{total}$");
ylabel("completion time")

% Right axis: distortion measure
yyaxis right
h(2) = plot(range_compratio_max, avg_distortion_over_compratio_max(:, plot_id), ...
    "Marker", marker_lines(map_plotting(calc_schemes(plot_id))), ...
    "LineWidth", 1.25, ...
    "LineStyle", style_lines(map_plotting(calc_schemes(plot_id))), ...
    "DisplayName", "$\max_{k} D_k(\beta_k)$");
ylabel("distortion measure")

fontsize(fig_time_distortion_twosided, scale=1.5)
legend(h, 'Location', 'east', 'FontSize', 14);

% Wider aspect ratio improves readability for dual-axis plots
fig_time_distortion_twosided.Position(3:4) = [750 420];

% Save two-axis plot of time vs. distortion
% save_figure(fig_time_distortion_twosided, base_path, file_name_distortion_twosided)
save_figure_globecom_folder(fig_time_distortion_twosided, base_path_out, file_name_distortion_twosided)
%% Load var_bandwidth results
% Start a new set of plots for sweeps over the available bandwidth.
clear
close all

%% Plot the avg. completion time over the bandwidth
% Visualize leader's cost for different available bandwidth values.
file_name_barplot = 'var_bandwidth';
plot_schemes = [1, 2, 3, 4];

% Input and output directories for the bandwidth sweep
base_path = fullfile("results", "vary_parameters", file_name_barplot);
base_path_out = fullfile("results", "plots_globecom", file_name_barplot);

% Expects variables such as range_bandwidth and avg_utility_leader_over_bandwidth
load(fullfile(base_path, [file_name_barplot, '_250.mat']))
close all

% Figure: leader's cost vs. bandwidth
fig_T_over_bandwidth = figure(1);

% Matrix [numBandwidths x numSchemes]: leader cost values
times_plot = avg_utility_leader_over_bandwidth(:, calc_schemes);

hold on
grid on
box on

h = gobjects(length(plot_schemes), 1);
% Map plotting styles to schemes for visual consistency across figures
map_plotting = [1 2 3 4 6 5];

[color_lines, marker_lines, style_lines] = load_line_setting();
for lines_iter = plot_schemes % [2 4 5 6 1 3]
    h(lines_iter) = plot(range_bandwidth, times_plot(:, lines_iter), ...
        'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        'LineWidth', 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

fontsize(fig_T_over_bandwidth, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

xlabel("bandwidth $B$ [Hz]")
ylabel("cost of the leader")

% Bandwidth spans orders of magnitude; log-scale improves readability
xscale log

% Cover the full range of leader cost across selected schemes
ylim([floor(min(min(times_plot(:, plot_schemes)))), ...
    ceil(max(max(times_plot(:, plot_schemes))))])

% Save leader's cost over bandwidth
% save_figure(fig_T_over_bandwidth, base_path, file_name_barplot)
save_figure_globecom_folder(fig_T_over_bandwidth, base_path_out, file_name_barplot)

%% Plot the avg. compression ratio over the bandwidth
% Show how the average compression ratio changes with the available bandwidth.
file_name_compratio = 'var_bandwidth_compratio';

% Figure: average compression ratio vs. bandwidth
fig_compratio_over_bandwidth = figure(2);

% Average across Monte Carlo runs along the 3rd dimension
compratio_plot = [mean(avg_compratio_over_bandwidth(:, calc_schemes, :), 3)];

xlabel("bandwidth $B$ [Hz]")
ylabel("average compression ratio")

grid on
hold on
box on

h = gobjects(length(plot_schemes), 1);

fontsize(fig_compratio_over_bandwidth, scale=1.5)

for lines_iter = plot_schemes
    h(lines_iter) = plot(range_bandwidth, compratio_plot(:, lines_iter), ...
        'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        'LineWidth', 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

lgd = legend(h, 'Location', 'northeast', 'FontSize', 14);
% Keep x-axis consistent with the cost-over-bandwidth figure
xscale log

% Add small bottom margin; ceil to include the max value nicely
ylim([floor(min(min(compratio_plot(:, plot_schemes)* 10)))/10 - 0.1, ...
    ceil(max(max(compratio_plot(:, plot_schemes))))])

% Save average compression ratio vs. bandwidth
% save_figure(fig_compratio_over_bandwidth, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_bandwidth, base_path_out, file_name_compratio)
