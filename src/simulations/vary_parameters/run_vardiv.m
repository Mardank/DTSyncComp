% Sweep diversity parameter div\_scenario and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures in results folders.
%
% This script uses get\_struct\_new\_div\_scenario to efficiently adapt the simulation
% structure for different diversity values, preserving settings while ensuring proper
% parameter distributions and spatial arrangements.

close all
clear

% Fix PRNG for reproducibility
rng(5, 'twister')

% Initial number of users/sensors and initial diversity scenario parameter
K_init = 96; % Starting value for K (kept fixed in this sweep)
div_scenario_init = 0.0;

% Build initial simulation structure and set simulation controls
sim_struct = get_complete_struct(K_init, div_scenario_init);
sim_struct.sim_setting.MC_max = 100; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-12; % min time step for stability

% Initialization for dual variable and optional scaling
sim_struct.sim_param.lambda_init_const = 0.05;

% Example of updating complexity baseline

% Define sweep over diversity parameter div_scenario \in [0, 1)
% Note: Avoiding div_scenario = 1.0 to prevent extreme heterogeneity
num_div = 16;
min_div = 0.0;
step_div = 1/num_div;
max_div = 1.0 - step_div;
range_div = min_div:step_div:max_div;
variation_max = length(range_div);

% Baseline schemes and indices to compute/plot
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc", "centr"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 4, 6];

% Preallocate aggregate metrics (per div, per scheme)
avg_T_over_div = zeros(variation_max, num_schemes);
avg_distortion_over_div = zeros(variation_max, num_schemes);
avg_utility_leader_over_div = zeros(variation_max, num_schemes);

% Per-user averages for additional diagnostics (stored as cell to handle per-user vectors)
avg_compratio_over_div = cell(variation_max, num_schemes);
avg_procDT_over_div = cell(variation_max, num_schemes);

avg_T_comp_over_div = cell(variation_max, num_schemes);
avg_T_trans_over_div = cell(variation_max, num_schemes);
avg_T_proc_over_div = cell(variation_max, num_schemes);

%% iterate over the parameter
% Parallel loop over diversity values; for each div, run all baseline schemes.
parfor var_iter = 1:variation_max
	div_current = range_div(var_iter);
	
	fprintf('Started VarDiv: %d/%d (div=%.2f);\n', var_iter, variation_max, div_current)

	% Adapt simulation structure for current div_scenario using get_struct_new_div_scenario
	% This preserves K and settings, updating only div_scenario-dependent data
	% Note: Changing div_scenario affects linspace distributions and indirectly affects H_k
	sim_struct_local = get_struct_new_div_scenario(sim_struct, div_current);
	
	% Vary over the baseline schemes
	bs_index = 1;
	for bs_iter = calc_schemes
		sim_struct_local.status_string = sprintf('\tVarDiv: iter = %.f/%.f, div = %.2f, schemes = %.f/%.f', ...
			var_iter, variation_max, div_current, bs_index, length(calc_schemes));

		sim_struct_local.baseline_mode = list_schemes(bs_iter);

		% Run stochastic evaluation (Monte Carlo aggregate inside)
		res_out = mc_evaluation(sim_struct_local);
		
		% Aggregate metrics for plotting
		avg_T_over_div(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
		avg_distortion_over_div(var_iter, bs_iter) = mean(res_out.distortion_measure_stackelberg);
		avg_utility_leader_over_div(var_iter, bs_iter) = mean(res_out.utility_leader_stackelberg);

		avg_compratio_over_div{var_iter, bs_iter} = mean(res_out.compression_ratio_stackelberg, 1);
		avg_procDT_over_div{var_iter, bs_iter} = mean(res_out.processing_stackelberg, 1);

		avg_T_comp_over_div{var_iter, bs_iter} = mean(res_out.T_comp_stackelberg, 1);
		avg_T_trans_over_div{var_iter, bs_iter} = mean(res_out.T_trans_stackelberg, 1);
		avg_T_proc_over_div{var_iter, bs_iter} = mean(res_out.T_proc_stackelberg, 1);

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

for schemes_iter = 1:length(calc_schemes)
	added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end

% Use LaTeX rendering for all plot elements
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

base_folder_name_div = 'var_div';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_div);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_div);
gen_output_folder(base_path_two)

legend_labels = added_legend;

map_plotting = [1 2 3 4 5]; % style index mapping
plot_order = [2 3 4 5 1]; % plotting order of series

%% Plot the avg. leader cost over div
file_name_div = 'var_div';

fig_T_over_div = figure(1);
fig_T_over_div = plot_metrics_vs_param( ...
	range_div(:), ...
	avg_utility_leader_over_div(:, calc_schemes), ...
	legend_labels, ...
	"diversity parameter", ...
	"cost of the leader", ...
	'XScale', 'linear', ...
	'LegendLocation', 'northwest', ...
	'LineStyleMap', map_plotting, ...
	'PlotOrder', plot_order, ...
	'FigureHandle', fig_T_over_div);

save_figure(fig_T_over_div, base_path, file_name_div)
save_figure_globecom_folder(fig_T_over_div, base_path_two, file_name_div)

%% Plot the avg. compression ratio over div
file_name_compratio = 'var_div_compratio';

compratio_plot = zeros(variation_max, length(calc_schemes));
for var_iter = 1:variation_max
	for bs_iter = 1:length(calc_schemes)
		compratio_plot(var_iter, bs_iter) = mean(avg_compratio_over_div{var_iter, calc_schemes(bs_iter)});
	end
end

fig_compratio_over_div = figure(2);
fig_compratio_over_div = plot_metrics_vs_param( ...
	range_div(:), ...
	compratio_plot, ...
	legend_labels, ...
	"diversity parameter", ...
	"average compression ratio", ...
	'XScale', 'linear', ...
	'LegendLocation', 'southwest', ...
	'LineStyleMap', map_plotting, ...
	'PlotOrder', plot_order, ...
	'FigureHandle', fig_compratio_over_div);

save_figure(fig_compratio_over_div, base_path, file_name_compratio)
save_figure_globecom_folder(fig_compratio_over_div, base_path_two, file_name_compratio)

%% Completion time versus distortion
file_name_distortion = 'var_time_distortion_div';

alpha = sim_struct.sim_param.scaling_time_distortion;
plot_id = 1;

fig_time_distortion_div = figure(3);
fig_time_distortion_div = plot_time_distortion_composite( ...
	range_div(:), ...
	avg_T_over_div(:, plot_id), ...
	avg_distortion_over_div(:, plot_id), ...
	alpha, ...
	"diversity parameter $\mathrm{div\\_scenario}$", ...
	'XScale', 'linear', ...
	'FigureHandle', fig_time_distortion_div);

save_figure(fig_time_distortion_div, base_path, file_name_distortion)

%% Plot the gain of proposed scheme vs baseline schemes (relative improvement)
file_name_gain = 'var_div_gain';

% Calculate relative improvement for utility leader (cost)
% improvement = (baseline - proposed) / baseline
proposed_scheme_idx = 1; % Index of proposed scheme in calc_schemes
baseline_schemes_idx = [2, 3, 4, 5]; % Indices of baseline schemes in calc_schemes

gain_utility_leader = zeros(variation_max, length(baseline_schemes_idx));
for i = 1:length(baseline_schemes_idx)
    baseline_idx = baseline_schemes_idx(i);
    gain_utility_leader(:, i) = (avg_utility_leader_over_div(:, baseline_idx) - ...
                                avg_utility_leader_over_div(:, proposed_scheme_idx)) ./ ...
                                avg_utility_leader_over_div(:, baseline_idx);
end

% Create legend for gain plot (excluding proposed scheme)
gain_legend_labels = legend_labels(baseline_schemes_idx);
for i = 1:length(gain_legend_labels)
    gain_legend_labels{i} = ['gain vs ' gain_legend_labels{i}];
end

fig_gain_over_div = figure(4);
fig_gain_over_div = plot_metrics_vs_param( ...
    range_div(:), ...
    gain_utility_leader, ...
    gain_legend_labels, ...
    "diversity parameter", ...
    "relative improvement of proposed scheme", ...
    'XScale', 'linear', ...
    'LegendLocation', 'best', ...
    'LineStyleMap', [2 3 4 5], ...
    'PlotOrder', [1 2 3 4], ...
    'FigureHandle', fig_gain_over_div);

save_figure(fig_gain_over_div, base_path, file_name_gain)
save_figure_globecom_folder(fig_gain_over_div, base_path_two, file_name_gain)

%% Save the workspace
% Figures and .mat saved under results/vary_parameters/var_div and results/plots_globecom/var_div for pub-ready plots
save(fullfile(base_path, [file_name_div, '.mat']))
