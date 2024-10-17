% close all
clear

% rng(4, 'twister')

K = 4;
L = 29;

% Load the struct
sim_struct = get_complete_struct(K, L);

%% Call stackelberg algorithm
res_out = stackelberg_algorithm(sim_struct);

if sim_struct.sim_setting.print_final_result
    fprintf('Stackelberg Game:\n T_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);
end

%% Test centralized algorithm
if sim_struct.sim_setting.minmax_objective
    res_alg_centralized = centralized_problem_minmax(sim_struct);
else 
    res_alg_centralized = centralized_problem_minsum(sim_struct);
end 

if sim_struct.sim_setting.print_final_result
    fprintf('Centralized:\n T_total = %f;\n', res_alg_centralized.T_opt);
end

%% Plot the simulation results over the iterations
fig_num = 1;
fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
    res_out.lambda_k_over_l, res_out.num_iteration, fig_num);
