% Sweep number of sensors K and evaluate metrics across baseline schemes.
% Produces result arrays and plotting figures in results folders.
% 
% This script uses get_struct_new_K to efficiently adapt the simulation structure
% for different K values, preserving all settings and parameters while ensuring
% proper parameter distributions and spatial arrangements.

close all
clear

% Fix PRNG for reproducibility
rng(8, 'twister')

% Initial number of users/sensors and diversity scenario parameter
K_init = 2; % Starting value for K
div_scenario = 0.6;

% Build initial simulation structure and set simulation controls
sim_struct = get_complete_struct(K_init, div_scenario);
sim_struct.sim_setting.MC_max = 250; % Monte Carlo iterations
sim_struct.sim_setting.t_step_min = 1e-15; % min time step for stability
sim_struct.sim_setting.save_runtimes = true;

% Initialization for dual variable and optional scaling
sim_struct.sim_param.lambda_init_const = 0.05;

% Define sweep over number of sensors K
min_K = 4;
step_K = 16;
max_K = 256;
range_K = min_K:step_K:max_K;
variation_max = length(range_K);

% Baseline schemes and indices to compute/plot
list_schemes = ["centr", "ps"];
num_schemes = length(list_schemes);

calc_schemes = [1 2];

% Preallocate aggregate metrics (per K, per scheme)
% Note: We need to handle variable K sizes, so we'll use cell arrays
avg_T_over_K = cell(variation_max, num_schemes);
avg_distortion_over_K = cell(variation_max, num_schemes);
avg_utility_leader_over_K = cell(variation_max, num_schemes);

avg_compratio_over_K = cell(variation_max, num_schemes);
avg_procDT_over_K = cell(variation_max, num_schemes);

avg_T_comp_over_K = cell(variation_max, num_schemes);
avg_T_trans_over_K = cell(variation_max, num_schemes);
avg_T_proc_over_K = cell(variation_max, num_schemes);

avg_iterations_over_K = zeros(variation_max, num_schemes);
avg_runtimes_cvx_over_K = zeros(variation_max, num_schemes);
avg_runtimes_stackelberg_over_K = zeros(variation_max, num_schemes);


%% iterate over the parameter
% Parallel loop over K values; for each K, run all baseline schemes.
parfor var_iter = 1:variation_max
    K_current = range_K(var_iter);
    
    fprintf('Started VarK: %d/%d (K=%d);\n', var_iter, variation_max, K_current)

    % Adapt simulation structure for current K using get_struct_new_K
    % This preserves all settings and parameters while updating K-dependent data
    % Note: Results across K will differ due to regenerated precomputed data; RNG is fixed at script start
    sim_struct_local = get_struct_new_K(sim_struct, K_current);
    
    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarK: iter = %.f/%.f, K = %d, schemes = %.f/%.f', ...
            var_iter, variation_max, K_current, bs_index, length(calc_schemes));

        % Set the baseline mode
        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        % Run stochastic evaluation (Monte Carlo aggregate inside)
        res_out = mc_evaluation(sim_struct_local);
    
        % Aggregate metrics for plotting
        avg_T_over_K{var_iter, bs_iter} = mean(res_out.T_total_stackelberg);
        avg_distortion_over_K{var_iter, bs_iter} = mean(res_out.distortion_measure_stackelberg);
        avg_utility_leader_over_K{var_iter, bs_iter} = mean(res_out.utility_leader_stackelberg);
    
        avg_compratio_over_K{var_iter, bs_iter} = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_K{var_iter, bs_iter} = mean(res_out.processing_stackelberg, 1);
    
        avg_T_comp_over_K{var_iter, bs_iter} = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_K{var_iter, bs_iter} = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_K{var_iter, bs_iter} = mean(res_out.T_proc_stackelberg, 1);
    
        avg_iterations_over_K(var_iter, bs_iter) = res_out.avg_iterations;
        avg_runtimes_stackelberg_over_K(var_iter, bs_iter) = mean(res_out.runtimes_stackelberg);
        avg_runtimes_cvx_over_K(var_iter, bs_iter) = mean(res_out.runtimes_cvx);
        
        % Prevent figure sprawl inside parallel workers
        close all
        bs_index = bs_index + 1;
    end
end

%% Convert cell arrays to matrices for plotting
% Convert scalar results to matrices
avg_T_over_K_matrix = zeros(variation_max, num_schemes);
avg_distortion_over_K_matrix = zeros(variation_max, num_schemes);
avg_utility_leader_over_K_matrix = zeros(variation_max, num_schemes);
avg_iterations_over_K_matrix = zeros(variation_max, num_schemes);

for var_iter = 1:variation_max
    avg_T_over_K_matrix(var_iter, 1) = avg_T_over_K{var_iter};
    avg_distortion_over_K_matrix(var_iter, 1) = avg_distortion_over_K{var_iter};
    avg_utility_leader_over_K_matrix(var_iter, 1) = avg_utility_leader_over_K{var_iter};
    avg_iterations_over_K_matrix(var_iter, 1) = avg_iterations_over_K(var_iter);
end

%% Init plotting phase
% Prepare legend strings and defaults for plotting
legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', ...
                  'fixed $f_k^\mathrm{DT}$ and $b_k$', 'no compression $(\beta_k = 1)$', 'centralized solution'};
added_legend = cell(1, num_schemes);

for schemes_iter = 1:num_schemes
    added_legend{schemes_iter} = legend_schemes{1}; % Using proposed scheme for ps
end

% Use LaTeX rendering for all plot elements
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

base_folder_name_K = 'var_K';

% Ensure output folders exist (raw results and publication plots)
base_path = fullfile("results", "vary_parameters", base_folder_name_K);
gen_output_folder(base_path)
base_path_two = fullfile("results", "plots_globecom", base_folder_name_K);
gen_output_folder(base_path_two)

legend_labels = added_legend;

map_plotting = [1, 2]; % style index mapping
plot_order = [2 3 4 5 1]; % plotting order of series

%% Save the workspace
% Figures and .mat saved under results/vary_parameters/var_K and results/plots_globecom/var_K for pub-ready plots
save(fullfile(base_path, [file_name_K, '.mat']))

%% Plot the avg. iterations and runtime over the number of sensors K
file_name_K = 'var_K_convergence';

fig_iter_runtime_over_K = figure(1);
clf(fig_iter_runtime_over_K);

% Create two-sided plot with iterations on left and runtime on right
yyaxis left
plot(range_K, avg_iterations_over_K(:, 2), '-o', ...
    'LineWidth', 1.5, 'MarkerSize', 10)
ylabel('Average Number of Iterations', 'Interpreter', 'latex', 'FontSize', 12)
ylim([0, max(avg_iterations_over_K(:, 2)) * 1.1])

yyaxis right
plot(range_K, avg_runtimes_cvx_over_K(:, 2), '-*', 'LineWidth', 1.5, 'MarkerSize', 10)
ylabel('Average Runtime (s)', 'Interpreter', 'latex', 'FontSize', 12)

hold on
grid on
box on

plot(range_K, avg_runtimes_stackelberg_over_K(:, 2), '--*', 'LineWidth', 1.5, 'MarkerSize', 10)
ylabel('Average Runtime (s)', 'Interpreter', 'latex', 'FontSize', 12)
ylim([0, max(avg_runtimes_stackelberg_over_K(:, 2)) * 1.1])

% Common x-axis
xlabel('Number of Sensors $K$', 'Interpreter', 'latex', 'FontSize', 12)
xlim([0, max(range_K) + 4])

% Add grid
grid on

% Add legend
legend({'Iterations', 'Runtime solving leaders Problem', 'Runtime - proposed scheme'}, ...
    'Interpreter', 'latex', 'FontSize', 11, 'Location', 'east')

% Adjust figure size for better visibility
fig_iter_runtime_over_K.Position(3:4) = [800, 500];

save_figure(fig_iter_runtime_over_K, base_path, file_name_K)
save_figure_globecom_folder(fig_iter_runtime_over_K, base_path_two, file_name_K)

%% Save the workspace
% Figures and .mat saved under results/vary_parameters/var_K and results/plots_globecom/var_K for pub-ready plots
save(fullfile(base_path, [file_name_K, '.mat']))
