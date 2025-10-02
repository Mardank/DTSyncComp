% close all
clear

%% Init plotting phase
calc_schemes = [1, 2, 3, 4];

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', ...
                  'fixed $f_k^\mathrm{DT}$ and $b_k$', 'no compression $(\beta_k = 1)$', 'centralized solution'};
added_legend = cell(1, length(calc_schemes));

for schemes_iter = 1:length(calc_schemes)
    added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();

base_folder_name_complexity = 'var_complexity_bandwidth';

base_path = fullfile("results", "vary_parameters", base_folder_name_complexity);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_complexity);
gen_output_folder(base_path_two)

%%
file_name = 'var_complexity_bandwidth';
fig_T_over_complexity_bandwidth = figure(1);
clf

subplot(1,2,1)
load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results\vary_parameters\var_complexity\var_complexity_500_new.mat', ...
    'avg_utility_leader_over_complexity', 'range_complexity')


plot_schemes = [1, 2, 3, 4];
times_plot = [avg_utility_leader_over_complexity(:, calc_schemes)];

hold on
grid on
box on

h_complexity = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5];

for lines_iter = [2 4 3 1]
    h_complexity(lines_iter) = plot(range_complexity, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        "DisplayName", string(added_legend(lines_iter)));
end

xlim([1.75*1e2 1 * 1e4])
ylim([floor(min(min(avg_utility_leader_over_complexity(:, 1:4)*2)))/2; ...
      ceil(max(max(avg_utility_leader_over_complexity(:, 1:4)))) - 2.5])

legend(h_complexity, 'Location', 'northwest', 'FontSize', 9)

xlabel("complexity $c_k$ [cycles/bit]")
ylabel("cost of the leader $U^\mathrm{l}$")
xscale log 

%
subplot(1,2,2)

load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results\vary_parameters\var_bandwidth\var_bandwidth_500_new.mat', ...
    'avg_utility_leader_over_bandwidth', 'range_bandwidth')

times_plot = avg_utility_leader_over_bandwidth(:, calc_schemes);

hold on
grid on
box on

h_bandwidth = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5];

for lines_iter = [2 4 3 1]
    h_bandwidth(lines_iter) = semilogy(range_bandwidth, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        "DisplayName", string(added_legend(lines_iter)));
end

xlim([1e2 1e4])
ylim([floor(min(min(avg_utility_leader_over_bandwidth(:, 1:4)*2)))/2; ...
      ceil(max(max(avg_utility_leader_over_bandwidth(:, 1:4))))])

legend(h_bandwidth, 'Location', 'northeast', 'FontSize', 9)

fontsize(fig_T_over_complexity_bandwidth, scale=1.5)


xlabel("bandwidth $B$ [Hz]")
ylabel("cost of the leader $U^\mathrm{l}$")

fig_T_over_complexity_bandwidth.Position(3:4) = [530 340] * 1.4;

xscale log
% yscale log 

save_figure(fig_T_over_complexity_bandwidth, ...
    base_path, file_name)
save_figure_globecom_folder(fig_T_over_complexity_bandwidth, ...
    base_path_two, file_name)

%% Completion time versus distortion two sided

load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results\vary_parameters\var_compratio_max\var_compratio_max_500_new.mat', ...
    'avg_T_over_compratio_max', 'avg_distortion_over_compratio_max','range_compratio_max')

base_folder_name_complexity = 'var_compratio_max';

base_path = fullfile("results", "vary_parameters", base_folder_name_complexity);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_complexity);
gen_output_folder(base_path_two)

file_name_distortion_twosided = 'var_time_distortion_two_sided_new';

fig_time_distortion_twosided = figure(2);
clf

grid on
box on
plot_schemes = [1 4];

h_twoside = gobjects(2*length(plot_schemes), 1);

xlabel("max compression ratio $\beta^\mathrm{max}$")

yyaxis left
ylabel("max completion time $T_k^\mathrm{total}$")
hold on

yyaxis right
ylabel("distortion measure $F(\beta)$")
hold on

for plot_id = 1:length(plot_schemes)
    tmp_id = plot_schemes(plot_id);
    yyaxis left
    h_twoside(plot_id*2 - 1) = plot(range_compratio_max, avg_T_over_compratio_max(:, tmp_id), ...
        "Marker", marker_lines(map_plotting(tmp_id)), ...
        "LineWidth", 1.25, ...
        "LineStyle", style_lines(map_plotting(tmp_id)), ...
        "DisplayName", string(added_legend(tmp_id)));
    
    yyaxis right
    h_twoside(plot_id*2) = plot(range_compratio_max, avg_distortion_over_compratio_max(:, tmp_id), ...
        "Marker", marker_lines(map_plotting(tmp_id)), ...
        "LineWidth", 1.25, ...
        "LineStyle", style_lines(map_plotting(tmp_id)), ...
        "DisplayName", string(added_legend(tmp_id)));
end

yyaxis left
fig_time_distortion_twosided.CurrentAxes.YLim(1) = 0;
yyaxis right
fig_time_distortion_twosided.CurrentAxes.YLim(1) = 0;

fontsize(fig_time_distortion_twosided, scale=1.5)
lgd = legend(h_twoside, 'Location', 'east', 'FontSize', 15);

save_figure(fig_time_distortion_twosided, ...
    base_path, file_name_distortion_twosided)
save_figure_globecom_folder(fig_time_distortion_twosided, ...
    base_path_two, file_name_distortion_twosided)

%% Plot the avg. completion time over the max compratio

load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results\vary_parameters\var_compratio_max\var_compratio_max_500_new.mat', ...
    'avg_utility_leader_over_compratio_max')

base_path = fullfile("results", "vary_parameters", 'var_compratio_max');
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", "var_compratio_max");
gen_output_folder(base_path_two)

file_name = 'var_compratio_max';

fig_T_over_compratio_max = figure(3);
clf

calc_schemes = [1 2 3 4 5];

added_legend = cell(1, length(calc_schemes));
for schemes_iter = 1:length(calc_schemes)
    added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end

times_plot = avg_utility_leader_over_compratio_max(:, calc_schemes);

hold on
grid on
box on

h = gobjects(length(calc_schemes), 1);
map_plotting = [1 2 3 4 6 5];

for lines_iter = [5 2 3 4 1]
    h(lines_iter) = plot(range_compratio_max, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(calc_schemes(lines_iter))), ...
        "Marker", marker_lines(map_plotting(calc_schemes(lines_iter))), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(calc_schemes(lines_iter))), ...
        "DisplayName", string(added_legend(lines_iter)));
end

ylim([8 22])
fontsize(fig_T_over_compratio_max, scale=1.5)

lgd = legend(h, 'Location', 'northeast', 'FontSize', 14);
lgd.Position(2) = lgd.Position(2) - 0.07;

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("cost of the leader $U^\mathrm{l}$")

save_figure(fig_T_over_compratio_max, ...
    base_path, file_name)
save_figure_globecom_folder(fig_T_over_compratio_max, ...
    base_path_two, file_name)

%% Plot the avg. compression ratio over the max compratio
file_name_compratio = 'var_compratio_max_compratio';

load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results\vary_parameters\var_compratio_max\var_compratio_max_500_new.mat', ...
    'avg_compratio_over_compratio_max')

fig_compratio_over_compratio_max = figure(4);
clf

compratio_plot = [mean(avg_compratio_over_compratio_max(:, calc_schemes, :), 3)];

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("average compression ratio $\bar{\beta}$")

grid on
hold on
box on

ylim([0, ceil(max(avg_compratio_over_compratio_max(:)))])

h = gobjects(length(calc_schemes), 1);

for lines_iter = [5 2 3 4 1]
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

save_figure(fig_compratio_over_compratio_max, ...
    base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_compratio_max, ...
    base_path_two, file_name_compratio)
