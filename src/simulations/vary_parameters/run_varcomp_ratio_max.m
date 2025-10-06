% Sweep maximum compression ratio beta^max and evaluate metrics across
% baseline schemes. Produces result arrays and plotting figures.

close all
clear

% Fix PRNG for reproducibility
rng(2, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 4;
div_scenario = 0.6;

% Build simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.MC_max = 500; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-12; % min time step for stability
% Optional tuning: initial lambda for dual updates
% sim_struct.sim_param.lambda_init_const = 0.5;

% Keep default bandwidth
sim_struct.sim_param.B = sim_struct.sim_param.B;

% max compression ratio range 
variation_max = 24;
min_compratio = 1;
max_compratio = 24;
range_compratio_max = linspace(min_compratio, max_compratio, variation_max);
% include additional points of interest for better curve resolution
range_compratio_max = sort([range_compratio_max, 1.125, 1.25, 1.375, 1.5, 1.75, 2.5]);
variation_max = length(range_compratio_max);

default_compratio_max_k = sim_struct.sim_env.compression_ratio_max_k;

% baseline schemes range
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 5];

% Create result range over variation and schemes
avg_T_over_compratio_max = zeros(variation_max, num_schemes);
avg_distortion_over_compratio_max = zeros(variation_max, num_schemes);
avg_utility_leader_over_compratio_max = zeros(variation_max, num_schemes);

avg_compratio_over_compratio_max = zeros(variation_max, num_schemes, K);
avg_procDT_over_compratio_max = zeros(variation_max, num_schemes, K);

avg_T_comp_over_compratio_max = zeros(variation_max, num_schemes, K);
avg_T_trans_over_compratio_max = zeros(variation_max, num_schemes, K);
avg_T_proc_over_compratio_max = zeros(variation_max, num_schemes, K);

%% iterate over the parameter
% Parallel loop over beta^max values; for each value, run all baseline schemes.
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)

    % Set the maximum compression ratio
    sim_struct_local.sim_env.compression_ratio_max_k = range_compratio_max(var_iter) * ones(K, 1);

    % Vary over the baeline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarBeta: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));
        
        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        res_out = mc_evaluation(sim_struct_local);
    
        avg_T_over_compratio_max(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_compratio_max(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_compratio_max(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);

        avg_compratio_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_compratio_max(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);
    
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

[color_lines, marker_lines, style_lines] = load_line_setting();

base_folder_name = 'var_compratio_max';

base_path = fullfile("results", "vary_parameters", base_folder_name);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", "var_max_compratio");
gen_output_folder(base_path_two)

%% Plot the avg. completion time over the max compratio
file_name = 'var_compratio_max';

% Figure: leader's cost vs. beta^max
fig_T_over_compratio_max = figure(1);
clf

% times_plot: [numBetaMax x numSchemes]
times_plot = avg_utility_leader_over_compratio_max(:, calc_schemes);

hold on
grid on
box on

h = gobjects(length(calc_schemes), 1);
map_plotting = [1 2 3 4 6 5];

for lines_iter = [2 4 5 1 3]
    h(lines_iter) = plot(range_compratio_max, times_plot(:, lines_iter), ...
        "Color", color_lines(map_plotting(calc_schemes(lines_iter))), ...
        "Marker", marker_lines(map_plotting(calc_schemes(lines_iter))), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(map_plotting(calc_schemes(lines_iter))), ...
        "DisplayName", string(added_legend(lines_iter)));
end

fontsize(fig_T_over_compratio_max, scale=1.5)

legend(h, 'Location', 'northeast', 'FontSize', 14);
% If needed, adjust legend position manually to avoid overlap
% lgd = legend(h, 'Location', 'northeast', 'FontSize', 14);
% lgd.Position(2) = 0.375;
% lgd.Position(2) = lgd.Position(2) + 0.05;

xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("cost of the leader")

save_figure(fig_T_over_compratio_max, ...
    base_path, file_name)
save_figure_globecom_folder(fig_T_over_compratio_max, ...
    base_path_two, file_name)

%% Plot the avg. compression ratio over the max compratio
file_name_compratio = 'var_compratio_max_compratio';

fig_compratio_over_compratio_max = figure(2);
clf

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

save_figure(fig_compratio_over_compratio_max, ...
    base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_compratio_max, ...
    base_path_two, file_name_compratio)

%% Completion time versus distortion two sided
file_name_distortion_twosided = 'var_time_distortion_two_sided';

fig_time_distortion_twosided = figure(3);
clf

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
    "DisplayName", "$T_k^\mathrm{total}$");
ylabel("completion time")
% ylim([0, ceil(max(avg_T_over_compratio_max(:, plot_id)))])

yyaxis right
h(2) = plot(range_compratio_max, avg_distortion_over_compratio_max(:, plot_id), ...
    "Marker", marker_lines(map_plotting(calc_schemes(plot_id))), ...
    "LineWidth", 1.25, ...
    "LineStyle", style_lines(map_plotting(calc_schemes(plot_id))), ...
    "DisplayName", "$\max_{k} D_k(\beta_k)$");
ylabel("distortion measure")

fontsize(fig_time_distortion_twosided, scale=1.5)
lgd = legend(h, 'Location', 'east', 'FontSize', 15);


fig_time_distortion_twosided.Position(3:4) = [560 280];

save_figure(fig_time_distortion_twosided, ...
    base_path, file_name_distortion_twosided)
save_figure_globecom_folder(fig_time_distortion_twosided, ...
    base_path_two, file_name_distortion_twosided)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_max_compratio';

fig_time_distortion_max_compratio = figure(4);
clf

alpha = sim_struct.sim_param.scaling_time_distortion;

fontsize(fig_time_distortion_max_compratio, scale=1.5)

plot_id = 1;
plot(range_compratio_max, ...
    [alpha .* avg_distortion_over_compratio_max(:, plot_id), ...
        avg_T_over_compratio_max(:, plot_id), ...
        avg_T_over_compratio_max(:, plot_id) + alpha .* avg_distortion_over_compratio_max(:, plot_id)]);
legend('distorion', 'completion time', 'time + distortion')

fontsize(fig_time_distortion_max_compratio, scale=1.2)

saveas(gcf, fullfile(base_path, [file_name_distortion, '.png']))
saveas(gcf, fullfile(base_path, file_name_distortion), 'epsc')
exportgraphics(gcf, fullfile(base_path, [file_name_distortion, '.pdf']))

save_figure(fig_time_distortion_max_compratio, ...
    base_path, file_name_distortion)

%% Save the workspace 
save(fullfile(base_path, [file_name, '.mat']))