clear
% close all

K = 4;
rng(2, 'twister')

% Load the system structures
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 500;
sim_struct.sim_setting.t_step_min = 1e-8;

sim_struct.sim_param.B = sim_struct.sim_param.B/100;

num_scenarios = 4;
Y_beta = zeros(num_scenarios, K);
Y_time = zeros(1, K);
T_comp = zeros(num_scenarios, K);
T_trans = zeros(num_scenarios, K);
T_proc = zeros(num_scenarios, K);
T_stacked = zeros(K*num_scenarios, 3);

ratios_k = [0.25; 0.75; 1.25; 1.75];

% Iterate over the scenarios
parfor var_iter = 1:num_scenarios
    sim_struct_local = sim_struct;
    sim_struct_local.status_string = sprintf('Barplot: schemes = %.f/%.f', ...
                var_iter, num_scenarios);
    
    if var_iter == 2
        sim_struct_local.sim_env.num_source_symbols_k = ...
            sim_struct_local.sim_env.num_source_symbols_k .* ratios_k;
        sim_struct_local.sim_env.Data_k = get_data_k(K, sim_struct_local.sim_env.std_source_k, ...
            sim_struct_local.sim_env.num_source_symbols_k);

        % sim_struct_local.sim_env.Data_k = sim_struct_local.sim_env.Data_k .* ratios_k;
    elseif var_iter == 3
        sim_struct_local.sim_env.P_kmax = sim_struct_local.sim_env.P_kmax .*  ratios_k;
    elseif var_iter == 4
        sim_struct_local.sim_env.compression_freq_k = sim_struct_local.sim_env.compression_freq_k .*  ratios_k;
    end
    
    res_out_default = mc_evaluation(sim_struct_local);
    
    mean_comp_ratio_default = mean(res_out_default.compression_ratio_stackelberg, 1);
    Y_beta(var_iter, :) = mean_comp_ratio_default;
    Y_time(var_iter) = mean(res_out_default.T_total_stackelberg);
    T_comp(var_iter, :) = mean(res_out_default.T_comp_stackelberg, 1);
    T_trans(var_iter, :) = mean(res_out_default.T_trans_stackelberg, 1);
    T_proc(var_iter, :) = mean(res_out_default.T_proc_stackelberg, 1);
end

for var_iter = 1:num_scenarios
    T_stacked((var_iter-1)*4+1:var_iter*4, :) ...
        = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';
end

%% Generate Plots
file_name_barplot = 'scenario_barplot';

base_path = fullfile("results", "scenario_barplot");
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom");
gen_output_folder(base_path_two)

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();
set(groot, 'DefaultAxesFontSize', 12)

text_barplot = {'$\begin{array}{c}\mathrm{Default} \\ \mathrm{scenario}\end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario}\colon \\ \mathrm{varied}~ D_k \end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario}\colon \\ \mathrm{varied}~ p_k \end{array}$', ...
                '$\begin{array}{c}\mathrm{Scenario}\colon \\ \mathrm{varied}~ f^\mathrm{S}_k \end{array}$'};
X = categorical(text_barplot);
X = reordercats(X,text_barplot);

fig_bar_plot = figure(1);
clf

subplot(2,1,2)
    
    b_beta = bar(X,Y_beta);
    hold on

    ylim_beta = ceil(max(Y_beta(:))*1.35);
    
    base_y = max(Y_beta);

    offset_x_in = 0.08;
    offset_x_out = 0.075;
    offset_y_in = ylim_beta * 0.1;
    offset_y_out = ylim_beta * 0.025;
    line_off_set_y = ylim_beta * 0.02;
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
    ylim([1 ylim_beta])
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
    
    ylim_time = ceil(max(sum(T_stacked, 2))*1.25);
    
    bar_id = (1:4) + 5;
    offset_x_in = 0.25;
    offset_x_out = 0.25;
    offset_y_in = ylim_time * 0.14;
    offset_y_out = ylim_time * 0.06;
    line_off_set_y = ylim_time * 0.01;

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
    ylim([0 ylim_time])

fontsize(fig_bar_plot, scale=1.2)
fig_bar_plot.Position(3:4) = [800 700];

saveas(gcf, fullfile(base_path, [file_name_barplot, '.png']))
saveas(gcf, fullfile(base_path, file_name_barplot), 'epsc')
exportgraphics(gcf, fullfile(base_path, [file_name_barplot, '.pdf']))
exportgraphics(gcf, fullfile(base_path_two, [file_name_barplot, '.pdf']))

savefig(fullfile(base_path, file_name_barplot))

%% Save the workspace 
save(fullfile(base_path, [file_name_barplot, '.mat']))
