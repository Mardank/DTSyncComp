% Sweep processing complexity c_k and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures in results folders.

close all
clear

% Fix PRNG for reproducibility
rng(4, 'twister')

% Number of users/sensors and diversity scenario parameter
K = 16;
div_scenario = 0.0;

% Build simulation structure and set simulation controls
sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 5; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-15; % min time step for stability

% Initialization for dual variable and optional scaling
sim_struct.sim_param.lambda_init_const = 0.05;
% sim_struct.sim_param.scaling_time_distortion = 0.03;

% Keep default bandwidth
sim_struct.sim_param.B = sim_struct.sim_param.B;

% Define sweep over processing complexity c_k per user
variation_max = 16;
min_complexity = 1 * 1e2;
max_complexity = 1 * 1e4;
range_complexity = logspace(log10(min_complexity), log10(max_complexity), variation_max);

% Keep a copy of defaults (handy if you need to restore later)
default_P_kmax = sim_struct.sim_env.P_kmax;

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per complexity, per scheme)
avg_T_over_complexity_stackelberg = zeros(variation_max, num_schemes);
avg_distortion_over_complexity = zeros(variation_max, num_schemes);
avg_utility_leader_over_complexity = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics
avg_compratio_over_complexity = zeros(variation_max, num_schemes, K);
avg_procDT_over_complexity = zeros(variation_max, num_schemes, K);

avg_T_comp_over_complexity = zeros(variation_max, num_schemes, K);
avg_T_trans_over_complexity = zeros(variation_max, num_schemes, K);
avg_T_proc_over_complexity = zeros(variation_max, num_schemes, K);


%% iterate over the parameter
% Parallel loop over complexity values; for each, run all baseline schemes.
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)

    % Set the transmit complexity
    sim_struct_local.sim_env.complexity_k = range_complexity(var_iter) * ones(K, 1);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarComp: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_complexity_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_distortion_over_complexity(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_complexity(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);

        avg_compratio_over_complexity(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_complexity(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_complexity(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_complexity(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_complexity(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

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

base_folder_name_complexity = 'var_complexity';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_complexity);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_complexity);
gen_output_folder(base_path_two)

[color_lines, marker_lines, style_lines] = load_line_setting();

%% Plot the avg. completion time over the transmit complexity 
file_name_complexity = 'var_complexity';
plot_schemes = calc_schemes;

% Figure: leader's cost vs. complexity c_k
fig_T_over_complexity = figure(1);
clf

% times_plot: [numComplexities x numSchemes]
times_plot = [avg_utility_leader_over_complexity(:, calc_schemes)];

hold on
grid on
box on

h = gobjects(length(plot_schemes), 1);
map_plotting = [1 2 3 4 6 5]; % style index mapping

for lines_iter = 1:length(plot_schemes) % [2 4 5 6 1 3]
    h(lines_iter) = plot(range_complexity, times_plot(:, lines_iter), ...
        "Color", color_lines(lines_iter), ...
        "Marker", marker_lines(lines_iter), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(lines_iter), ...
        "DisplayName", string(added_legend(lines_iter)));
end

% Y-limits tuned for readability; adjust as needed per dataset
ylim([0.75; ...
      ceil(max(max(avg_utility_leader_over_complexity(:, 1:4)))) - 1])

fontsize(fig_T_over_complexity, scale=1.5)

legend(h, 'Location', 'northwest', 'FontSize', 14)

xlabel("complexity $c_k$")
ylabel("cost of the leader")
xscale log 

save_figure(fig_T_over_complexity, ...
    base_path, file_name_complexity)
save_figure_globecom_folder(fig_T_over_complexity, ...
    base_path_two, file_name_complexity)

%% Plot the avg. compression ratio over the transmit complexity 
file_name_compratio = 'var_complexity_compratio';
plot_schemes = calc_schemes;

% Figure: average compression ratio vs. complexity c_k
fig_compratio_over_complexity = figure(2);
clf 

% Average across Monte Carlo runs (3rd dimension)
compratio_plot = [mean(avg_compratio_over_complexity(:, calc_schemes, :), 3)];

xlabel("complexity $c_k$")
ylabel("average compression ratio")

grid on
hold on
box on

% Suggested limits if you want consistent axes across runs
% ylim([floor(min(min(avg_compratio_over_complexity(:, plot_schemes)))); ...
%       ceil(max(max(avg_compratio_over_complexity(:, plot_schemes))))])

h = gobjects(length(plot_schemes), 1);

fontsize(fig_compratio_over_complexity, scale=1.5)

for lines_iter = 1:length(plot_schemes)
    h(lines_iter) = plot(range_complexity, compratio_plot(:, lines_iter), ...
        "Color", color_lines(lines_iter), ...
        "Marker", marker_lines(lines_iter), ...
        "LineWidth", 1.5, ...
        "LineStyle", style_lines(lines_iter), ...
        "DisplayName", string(added_legend(lines_iter)));
end

% Keep x-axis consistent with previous figure
xscale log

legend(h, 'Location', 'northeast', 'FontSize', 14)

save_figure(fig_compratio_over_complexity, ...
    base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_complexity, ...
    base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_complexity';

% Figure: components and combined (time + alpha*distortion) vs. complexity
fig_time_distortion_complexity = figure(3);
alpha = sim_struct.sim_param.scaling_time_distortion;

fontsize(fig_time_distortion_complexity, scale=1.5)

plot_id = 1;
plot(range_complexity, ...
    [alpha .* avg_distortion_over_complexity(:, plot_id), ...
        avg_T_over_complexity_stackelberg(:, plot_id), ...
        avg_T_over_complexity_stackelberg(:, plot_id) + alpha .* avg_distortion_over_complexity(:, plot_id)]);
legend('distorion', 'completion time', 'time + distortion')

xscale log 

fontsize(fig_time_distortion_complexity, scale=1.2)

save_figure(fig_time_distortion_complexity, ...
    base_path, file_name_distortion)

%% Save the workspace
save(fullfile(base_path, [file_name_complexity, '.mat']))