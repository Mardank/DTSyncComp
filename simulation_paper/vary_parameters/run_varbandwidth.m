
close all
clear

% rng(2, 'twister')

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 2;
sim_struct.sim_setting.t_step_min = 1e-8;

% sim_struct.sim_param.beta_max = 3;
% sim_struct.sim_env.compression_ratio_max_k = sim_struct.sim_param.beta_max * ones(K, 1);
% sim_struct.sim_param.compression_alg_const = 3;

variation_max = 16;
min_bandwidth = 100;
max_bandwidth = sim_struct.sim_param.B;

range_bandwidth = logspace(log10(min_bandwidth), log10(max_bandwidth), variation_max);

default_P_kmax = sim_struct.sim_env.P_kmax;

list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 5];
% calc_schemes = [1, 2, 3, 4, 5, 6];

avg_T_over_bandwidth_stackelberg = zeros(variation_max, num_schemes);
avg_distortion_over_bandwidth = zeros(variation_max, num_schemes);
avg_utility_leader_over_bandwidth = zeros(variation_max, num_schemes);

avg_compratio_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_procDT_over_bandwidth = zeros(variation_max, num_schemes, K);

avg_T_comp_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_T_trans_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_T_proc_over_bandwidth = zeros(variation_max, num_schemes, K);

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', ...
                  'fixed $f_k^\mathrm{DT}$ and $b_k$', 'no compression $(\beta_k = 1)$', 'centralized solution'};
added_legend = cell(1, length(calc_schemes));


%% iterate over the parameter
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

        res_out = mc_evaluation(sim_struct_local);
    
        avg_T_over_bandwidth_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_bandwidth(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_bandwidth(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);

        avg_compratio_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

        close all
        bs_index = bs_index + 1;
    end

end

for schemes_iter = 1:length(calc_schemes)
    added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();

%% Plot the avg. completion time over the bandwidth
file_name = 'var_bandwidth';
plot_schemes = [1, 2, 3, 4];

base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", file_name);
gen_output_folder(base_path_two)

fig_T_over_bandwidth = figure(1);
clf

times_plot = avg_utility_leader_over_bandwidth(:, calc_schemes);

hold on
grid on
box on

h = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5];

for lines_iter = plot_schemes % [2 4 5 6 1 3]
    h(lines_iter) = semilogy(range_bandwidth, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(lines_iter)), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_T_over_bandwidth, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14)

xlabel("bandwidth $B$ [Hz]")
ylabel("cost of the leader")

xscale log
% yscale log 

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
exportgraphics(gcf, fullfile(base_path, [file_name, '.pdf']))
exportgraphics(gcf, fullfile(base_path_two, [file_name, '.pdf']))

savefig(fullfile(base_path, file_name))

%% Plot the avg. compression ratio over the bandwidth
file_name_compratio = 'var_bandwidth_compratio';
plot_schemes = [1, 2, 3, 4, 5];

fig_compratio_over_bandwidth = figure(2);
compratio_plot = [mean(avg_compratio_over_bandwidth(:, calc_schemes, :), 3)];

xlabel("bandwidth $B$ [Hz]")
ylabel("average compression ratio")

grid on
hold on
box on

% ylim([0, ceil(max(avg_compratio_over_bandwidth(:)) * 10)/10])

h = gobjects(length(plot_schemes), 1);

fontsize(fig_compratio_over_bandwidth, scale=1.5)

for lines_iter = plot_schemes % [2 4 5 6 1 3]
    h(lines_iter) = plot(range_bandwidth, compratio_plot(:, lines_iter), 'Color', color_lines(map_plotting(lines_iter)), ...
        "Marker", marker_lines(map_plotting(lines_iter)),'LineWidth', 1.5, "LineStyle", style_lines(map_plotting(lines_iter)), ...
        'DisplayName', string(added_legend(lines_iter)));
end

lgd = legend(h, 'Location', 'best', 'FontSize', 14);
lgd.Position(2) = lgd.Position(2) + 0.08;
xscale log

saveas(gcf, fullfile(base_path, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path, file_name_compratio), 'epsc')
exportgraphics(gcf, fullfile(base_path, [file_name_compratio, '.pdf']))
exportgraphics(gcf, fullfile(base_path_two, [file_name_compratio, '.pdf']))

savefig(fullfile(base_path, file_name_compratio))

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_bandwidth';

fig_time_distortion_bandwidth = figure(3);
alpha = sim_struct.sim_param.scaling_time_distortion;

fontsize(fig_time_distortion_bandwidth, scale=1.5)

plot(range_bandwidth, ...
    [alpha .* avg_distortion_over_bandwidth(:, 1), ...
        avg_T_over_bandwidth_stackelberg(:, 1), ...
        avg_T_over_bandwidth_stackelberg(:, 1) + alpha .* avg_distortion_over_bandwidth(:, 1)]);
legend('distorion', 'completion time', 'time + distortion')

fontsize(fig_time_distortion_bandwidth, scale=1.2)

saveas(gcf, fullfile(base_path, [file_name_distortion, '.png']))
saveas(gcf, fullfile(base_path, file_name_distortion), 'epsc')
exportgraphics(gcf, fullfile(base_path, [file_name_distortion, '.pdf']))

savefig(fullfile(base_path, file_name_distortion))

%% Save the workspace
save(fullfile(base_path, [file_name, '.mat']))
