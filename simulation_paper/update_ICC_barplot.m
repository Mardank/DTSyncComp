
clear
close all

%% Load data bar plots
file_name_barplot = 'scenario_barplot';

base_path = fullfile("results", "scenario_barplot");
base_path_out = fullfile("results", "plots_ICC");

load(fullfile(base_path, [file_name_barplot, '.mat']))
close all

%% Generate Bar Plots beta
[color_lines, marker_lines, style_lines] = load_line_setting();
set(groot, 'DefaultAxesFontSize', 12)

text_barplot = {'$\begin{array}{c}\mathrm{Default} \\ \mathrm{scenario}\end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario}\colon \\ \mathrm{varied}~ D_k \end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario}\colon \\ \mathrm{varied}~ p_k \end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario}\colon \\ \mathrm{varied}~ f^\mathrm{S}_k \end{array}$'};
X = categorical(text_barplot);
X = reordercats(X,text_barplot);

fig_bar_plot_beta = figure();
    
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

fontsize(fig_bar_plot_beta, scale=1.2)
fig_bar_plot_beta.Position = [100 100 800 315];

% saveas(gcf, fullfile(base_path_out, ['scenario_barplot_compratio', '.png']))
saveas(gcf, fullfile(base_path_out, 'scenario_barplot_compratio'), 'epsc')
% savefig(fullfile(base_path_out, 'scenario_barplot_compratio'))

%% Generate Bar Plots beta
fig_bar_plot_time = figure();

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

fontsize(fig_bar_plot_time, scale=1.2)
fig_bar_plot_time.Position = [100 100 800 315];


% saveas(gcf, fullfile(base_path_out, ['scenario_barplot_time', '.png']))
saveas(gcf, fullfile(base_path_out, 'scenario_barplot_time'), 'epsc')
% savefig(fullfile(base_path_out, 'scenario_barplot_time'))

%% Plot with subplots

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