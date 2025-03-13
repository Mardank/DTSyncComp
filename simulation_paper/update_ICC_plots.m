close all
clear

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

%% Plot the avg. completion time over the transmit power 
file_name_power = 'var_power';

base_path = fullfile("results", "vary_parameters", file_name_power);
base_path_out = fullfile("results", "plots_ICC", file_name_power);

load(fullfile(base_path, [file_name_power, '.mat']))
close all

avg_T_over_power_centr = load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results_centr\vary_parameters\var_power\var_power.mat', 'avg_T_over_power_stackelberg').avg_T_over_power_stackelberg;

fig_T_over_power = figure(1);
added_legend(6) = {'centralized solution'};

times_plot = [avg_T_over_power_stackelberg(:, calc_schemes), avg_T_over_power_centr(1:end, 1)];

hold on
grid on
box on

h = gobjects(6, 1);
map_plotting = [1 2 3 4 6 5];

[color_lines, marker_lines, style_lines] = load_line_setting();
for lines_iter = [2 4 5 6 1 3]
    h(lines_iter) = semilogy(range_power, times_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

fontsize(fig_T_over_power, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

xlabel("transmit power $p_k$ [W]")
ylabel("max completion time [s]")
yscale log 

% xlim([0 32])

% saveas(gcf, fullfile(base_path_out, [file_name_power, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_power), 'epsc')
% savefig(fullfile(base_path_out, file_name_power))

%% Plot the avg. compression ratio over the transmit power 
file_name_compratio = 'var_power_compratio';

fig_compratio_over_power = figure(2);

avg_compratio_over_power_centr = load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results_centr\vary_parameters\var_power\var_power.mat', 'avg_compratio_over_power').avg_compratio_over_power;
compratio_plot = [mean(avg_compratio_over_power(:, calc_schemes, :), 3), avg_compratio_over_power_centr(1:16, 1)];

xlabel("transmit power $p_k$ [W]")
ylabel("average compression ratio")

grid on
hold on
box on

ylim([0.9, ceil(max(avg_compratio_over_power(:)) * 10)/10])

h = gobjects(6, 1);

fontsize(fig_compratio_over_power, scale=1.5)

for lines_iter = [2  4 5 6 1 3]
    h(lines_iter) = plot(range_power, compratio_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

legend(h, 'Location', 'northeast', 'FontSize', 14)

% saveas(gcf, fullfile(base_path_out, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_compratio), 'epsc')
% savefig(fullfile(base_path_out, file_name_compratio))

%% Load var_compratio_max results
clear
close all

%% Plot the avg. completion time over the max compratio
file_name_compratio_max = 'var_compratio_max';

base_path = fullfile("results", "vary_parameters", file_name_compratio_max);
base_path_out = fullfile("results", "plots_ICC", "var_max_compratio");

load(fullfile(base_path, [file_name_compratio_max, '.mat']))
close all

avg_T_over_compratio_max_centr = load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results_centr\vary_parameters\var_compratio_max\var_compratio_max.mat', 'avg_T_over_compratio_max').avg_T_over_compratio_max;
times_plot = [avg_T_over_compratio_max(:, calc_schemes), avg_T_over_compratio_max_centr(1:end, 1)];


fig_T_over_compratio_max = figure();
added_legend(6) = {'centralized solution'};

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("max completion time [s]")

grid on
hold on
box on

h = gobjects(6, 1);

map_plotting = [1 2 3 4 6 5];

[color_lines, marker_lines, style_lines] = load_line_setting();
for lines_iter = [2 4 5 6 1 3]
    h(lines_iter) = plot(range_compratio_max, times_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

fontsize(fig_T_over_compratio_max, scale=1.5)

lgd = legend(h, 'Location', 'east', 'FontSize', 14);
lgd.Position(2) = 0.375;

% saveas(gcf, fullfile(base_path_out, [file_name_compratio_max, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_compratio_max), 'epsc')
% savefig(fullfile(base_path_out, file_name_compratio_max))


%% Plot the avg. compression ratio over the max compratio
file_name_compratio = 'var_compratio_max_compratio';

fig_compratio_over_compratio_max = figure(2);

avg_compratio_over_compratio_max_centr = load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results_centr\vary_parameters\var_compratio_max\var_compratio_max.mat', 'avg_compratio_over_compratio_max').avg_compratio_over_compratio_max;
compratio_plot = [mean(avg_compratio_over_compratio_max(:, calc_schemes, :), 3), avg_compratio_over_compratio_max_centr(1:end, 1)];

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("average compression ratio")

grid on
hold on
box on

ylim([0.9, ceil(max(avg_compratio_over_compratio_max(:)) * 10)/10])

for lines_iter = [2  4 5 6 1 3]
    h(lines_iter) = plot(range_compratio_max, compratio_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

fontsize(fig_compratio_over_compratio_max, scale=1.5)

lgd = legend(h, 'Location', 'east', 'FontSize', 14);
lgd.Position(2) = lgd.Position(2) - 0.05;

% saveas(gcf, fullfile(base_path_out, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_compratio), 'epsc')
% savefig(fullfile(base_path_out, file_name_compratio))

%% Load var_bandwidth results
clear
close all

%% Plot the avg. completion time over the bandwidth
file_name_barplot = 'var_bandwidth';

base_path = fullfile("results", "vary_parameters", file_name_barplot);
base_path_out = fullfile("results", "plots_ICC", file_name_barplot);

load(fullfile(base_path, [file_name_barplot, '.mat']))
close all

avg_T_over_bandwidth_centr = load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results_centr\vary_parameters\var_bandwidth\var_bandwidth.mat', 'avg_T_over_bandwidth_stackelberg').avg_T_over_bandwidth_stackelberg;

fig_T_over_bandwidth = figure(1);
added_legend(6) = {'centralized solution'};

times_plot = [avg_T_over_bandwidth_stackelberg(:, calc_schemes), avg_T_over_bandwidth_centr(1:end, 1)];

hold on
grid on
box on

h = gobjects(6, 1);
map_plotting = [1 2 3 4 6 5];

[color_lines, marker_lines, style_lines] = load_line_setting();
for lines_iter = [2 4 5 6 1 3]
    h(lines_iter) = semilogy(range_bandwidth, times_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

fontsize(fig_T_over_bandwidth, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

xlabel("bandwidth $B$ [Hz]")
ylabel("max completion time [s]")
xscale log


% saveas(gcf, fullfile(base_path_out, [file_name_bandwidth, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_barplot), 'epsc')
% savefig(fullfile(base_path_out, file_name_bandwidth))

%% Plot the avg. compression ratio over the bandwidth
file_name_compratio = 'var_bandwidth_compratio';

fig_compratio_over_bandwidth = figure(2);

avg_compratio_over_bandwidth_centr = load('C:\Users\mk9zd\Documents\MATLAB\compression-stackelberg\results_centr\vary_parameters\var_bandwidth\var_bandwidth.mat', 'avg_compratio_over_bandwidth').avg_compratio_over_bandwidth;
compratio_plot = [mean(avg_compratio_over_bandwidth(:, calc_schemes, :), 3), avg_compratio_over_bandwidth_centr(1:end, 1)];

xlabel("bandwidth $B$ [Hz]")
ylabel("average compression ratio")

grid on
hold on
box on

ylim([0.9, ceil(max(avg_compratio_over_bandwidth(:)) * 10)/10])

h = gobjects(6, 1);

fontsize(fig_compratio_over_bandwidth, scale=1.5)

for lines_iter = [2  4 5 6 1 3]
    h(lines_iter) = plot(range_bandwidth, compratio_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

lgd = legend(h, 'Location', 'best', 'FontSize', 14);
lgd.Position(2) = lgd.Position(2) + 0.08;
xscale log

% saveas(gcf, fullfile(base_path_out, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_compratio), 'epsc')
% savefig(fullfile(base_path_out, file_name_compratio))


%% clear results
clear
close all

%% Load data bar plots
clear

file_name_barplot = 'scenario_barplot';

base_path = fullfile("results", "scenario_barplot");
base_path_out = fullfile("results", "plots_ICC");

load(fullfile(base_path, [file_name_barplot, '.mat']))
close all

% Generate Bar Plots
[color_lines, marker_lines, style_lines] = load_line_setting();
set(groot, 'DefaultAxesFontSize', 12)

text_barplot = {'$\begin{array}{c}\mathrm{Default} \\ \mathrm{scenario}\end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario} \\ \mathrm{fixed}~f^\mathrm{DT}_k \end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario} \\ \mathrm{fixed}~b_k\end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario~fixed} \\ f^\mathrm{DT}_k~\mathrm{and}~b_k \end{array}$'};
X = categorical(text_barplot);
X = reordercats(X,text_barplot);

fig_bar_plot = figure();

subplot(2,1,2)
    
    b_beta = bar(X,Y_beta);
    hold on

    base_y = 1.55;

    offset_x_in = 0.08;
    offset_x_out = 0.075;
    offset_y_in = 0.1;
    offset_y_out = 0.025;
    line_off_set_y = 0.02;
    points_offset_x = [- offset_x_out, - offset_x_in, offset_x_in, offset_x_out];
    points_offset_y = [offset_y_out, offset_y_in, offset_y_in, offset_y_out];

    for i = 1:K
        point_text = [b_beta(i).XEndPoints(2) + points_offset_x(i), ...
                      base_y + points_offset_y(i)];
        text(point_text(1), point_text(2), sprintf('$k=%d$', i), "Interpreter", "latex", ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
        plot([point_text(1), b_beta(i).XEndPoints(2)], ...
             [point_text(2) + line_off_set_y, b_beta(i).YData(2)], "k-", 'Linewidth', 0.75)
    end

    grid on
    ylim([1 2])
    lgd_1 = legend('$\beta_1$', '$\beta_2$', '$\beta_3$', '$\beta_4$', 'Location', 'northwest');
    colororder('reef')
    set(lgd_1, 'FontSize', 12);

    ylabel('compression ratio $\beta_k$')

subplot(2,1,1)

    bars_color = color_bars();
    
    newY = reshape([reshape(T_stacked,4,[]); zeros(1,numel(T_stacked)/4)],[],3);
    b_time = bar(newY,'stacked');
    num_scenarios = length(text_barplot);
    xlim([0 num_scenarios*(K+1)])
    set(gca,'XTick',(K+1)/2:(K+1):num_scenarios*(K+1))
    set(gca,'XTickLabel', text_barplot)
    grid on
    hold on
    
    bar_id = (1:4) + 5;
    
    offset_x_in = 0.25;
    offset_x_out = 0.25;
    offset_y_in = 7;
    offset_y_out = 3;
    line_off_set_y = 0.5;

    points_offset_x = [- offset_x_out, - offset_x_in, offset_x_in, offset_x_out];
    points_offset_y = [offset_y_out, offset_y_in, offset_y_in, offset_y_out];

    for j = 1:K
        i = bar_id(j);
        
        point_text = [b_time(3).XEndPoints(i) + points_offset_x(j), ...
                      sum(newY(i, :)) + points_offset_y(j)];
        text(point_text(1), point_text(2), sprintf('$k=%d$', j), "Interpreter", "latex", ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
        plot([point_text(1), b_time(3).XEndPoints(i)], ...
             [point_text(2) + line_off_set_y, sum(newY(i, :))], "k-", 'Linewidth', 0.75)
    end

    for j = 1:3
        b_time(j).FaceColor = bars_color(j+1);
    end

    ylabel('completion time [s]')
    lgd_2 = legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$', 'Location', 'northwest');
    lgd_2.Location = 'northwest';
    set(lgd_2, 'FontSize', 12);
    % lgd_2.Position(4) = 0.16;
    ylim([0 50])

fontsize(fig_bar_plot, scale=1.2)
fig_bar_plot.Position = [100 100 800 700];


% saveas(gcf, fullfile(base_path_out, [file_name_barplot, '.png']))
saveas(gcf, fullfile(base_path_out, file_name_barplot), 'epsc')
% savefig(fullfile(base_path_out, file_name_barplot))
