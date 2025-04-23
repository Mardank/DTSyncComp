close all
clear

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

%% Plot the avg. completion time over the transmit power 
file_name_power = 'var_power';
plot_schemes = [1, 2, 3, 4];

base_path = fullfile("results", "vary_parameters", file_name_power);
base_path_out = fullfile("results", "plots_globecom", file_name_power);

load(fullfile(base_path, [file_name_power, '_250.mat']))
close all

fig_T_over_power = figure(1);

times_plot = [avg_utility_leader_over_power(:, calc_schemes)];

hold on
grid on
box on

h = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5];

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
yscale log 

ylim([floor(min(min(times_plot(:, plot_schemes)))), ...
    120])

% save_figure(fig_T_over_power, base_path, file_name_power)
save_figure_globecom_folder(fig_T_over_power, base_path_out, file_name_power)

%% Plot the avg. compression ratio over the transmit power 
file_name_compratio = 'var_power_compratio';

fig_compratio_over_power = figure(2);

compratio_plot = [mean(avg_compratio_over_power(:, calc_schemes, :), 3)];

xlabel("transmit power $p_k$ [W]")
ylabel("average compression ratio")

grid on
hold on
box on

ylim([floor(min(min(avg_compratio_over_power(:, plot_schemes))-1)); ...
      ceil(max(max(avg_compratio_over_power(:, plot_schemes))))])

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

ylim([floor(min(min(compratio_plot(:, plot_schemes)))), ...
    ceil(max(max(compratio_plot(:, plot_schemes))))-1])

% save_figure(fig_compratio_over_power, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_power, base_path_out, file_name_compratio)

%% Load var_compratio_max results
clear
close all

%% Plot the avg. completion time over the max compratio
file_name_compratio_max = 'var_compratio_max';
plot_schemes = [1, 2, 3, 4];

base_path = fullfile("results", "vary_parameters", file_name_compratio_max);
base_path_out = fullfile("results", "plots_globecom", "var_max_compratio");

load(fullfile(base_path, [file_name_compratio_max, '_250.mat']))
close all

times_plot = avg_utility_leader_over_compratio_max(:, calc_schemes);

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

lgd = legend(h, 'Location', 'southeast', 'FontSize', 14);

% ylim([floor(min(min(times_plot(:, plot_schemes)))), ...
%     ceil(max(max(times_plot(:, plot_schemes))))])

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("cost of the leader")

% save_figure(fig_T_over_compratio_max, base_path, file_name)
save_figure_globecom_folder(fig_T_over_compratio_max, base_path_out, file_name)

%% Plot the avg. compression ratio over the max compratio
file_name_compratio = 'var_compratio_max_compratio';

fig_compratio_over_compratio_max = figure(2);

compratio_plot = [mean(avg_compratio_over_compratio_max(:, calc_schemes, :), 3)];

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("average compression ratio")

grid on
hold on
box on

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
lgd.Position(2) = lgd.Position(2) + 0.05;

% save_figure(fig_compratio_over_compratio_max, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_compratio_max, base_path_out, file_name_compratio)

%% Completion time versus distortion two sided
file_name_distortion_twosided = 'var_time_distortion_two_sided';

fig_time_distortion_twosided = figure(3);

grid on
hold on
box on

plot_id = 1;
h = gobjects(2, 1);

xlabel("max compression ratio $\beta^\mathrm{max}$")

yyaxis left
h(1) = plot(range_compratio_max, avg_T_over_compratio_max(:, plot_id), ...
    "Marker", marker_lines(map_plotting(calc_schemes(plot_id))), ...
    "LineWidth", 1.25, ...
    "LineStyle", style_lines(map_plotting(calc_schemes(plot_id))), ...
    "DisplayName", "$\max_{k}T_k^\mathrm{total}$");
ylabel("completion time")

yyaxis right
h(2) = plot(range_compratio_max, avg_distortion_over_compratio_max(:, plot_id), ...
    "Marker", marker_lines(map_plotting(calc_schemes(plot_id))), ...
    "LineWidth", 1.25, ...
    "LineStyle", style_lines(map_plotting(calc_schemes(plot_id))), ...
    "DisplayName", "$\max_{k} D_k(\beta_k)$");
ylabel("distortion measure")

fontsize(fig_time_distortion_twosided, scale=1.5)
lgd = legend(h, 'Location', 'east', 'FontSize', 14);

fig_time_distortion_twosided.Position(3:4) = [750 420];

% save_figure(fig_time_distortion_twosided, base_path, file_name_distortion_twosided)
save_figure_globecom_folder(fig_time_distortion_twosided, base_path_out, file_name_distortion_twosided)
%% Load var_bandwidth results
clear
close all

%% Plot the avg. completion time over the bandwidth
file_name_barplot = 'var_bandwidth';
plot_schemes = [1, 2, 3, 4];

base_path = fullfile("results", "vary_parameters", file_name_barplot);
base_path_out = fullfile("results", "plots_globecom", file_name_barplot);

load(fullfile(base_path, [file_name_barplot, '_250.mat']))
close all

fig_T_over_bandwidth = figure(1);

times_plot = avg_utility_leader_over_bandwidth(:, calc_schemes);

hold on
grid on
box on

h = gobjects(length(plot_schemes), 1);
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

xscale log

ylim([floor(min(min(times_plot(:, plot_schemes)))), ...
    ceil(max(max(times_plot(:, plot_schemes))))])

% save_figure(fig_T_over_bandwidth, base_path, file_name)
save_figure_globecom_folder(fig_T_over_bandwidth, base_path_out, file_name)

%% Plot the avg. compression ratio over the bandwidth
file_name_compratio = 'var_bandwidth_compratio';

fig_compratio_over_bandwidth = figure(2);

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
xscale log

ylim([floor(min(min(compratio_plot(:, plot_schemes)* 10)))/10 - 0.1, ...
    ceil(max(max(compratio_plot(:, plot_schemes))))])

% save_figure(fig_compratio_over_bandwidth, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_bandwidth, base_path_out, file_name_compratio)
