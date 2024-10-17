% close all
clear

% rng(3, 'twister')

K = 8;
L = 29;

% Load the system structures
sim_param = get_param_struct();
sim_env = get_env_struct(K, sim_param);
sim_setting = get_setting_struct();

sim_env.Data_k = sim_env.Data_k .* rand(K, 1) * 2;
sim_env.complexity_k = sim_env.complexity_k .* rand(K, 1) * 2;
sim_env.compression_freq_k = sim_env.compression_freq_k .* rand(K, 1) * 2;
sim_env.P_kmax = sim_env.P_kmax .* rand(K, 1) * 2 + 0.01;

dim_lambda_k = 2;

if K == 3
    lambda_init = [25, 5; 4, 60; 30, 30];
else 
    lambda_init = round(rand(K,2) * 100);
end

lambda_k = lambda_init .* ones(K, 1);

lambda_k_over_l = zeros(K, dim_lambda_k, L+1);
lambda_k_over_l(:, :, 1) = lambda_k;

T_total_over_l = zeros(1, L);

rate_k_over_l = zeros(K, L);
bandwidth_k_over_l = zeros(K, L);
processing_freq_server_k_over_l = zeros(K, L);

T_total_last = 0;

% Iterative 
for l_iter = 1:L
    %% Leader optimization problem
    result_leader = leader_opt_problem_minsum(K, lambda_k, sim_env, sim_param, sim_setting);
    
    fprintf('(l = %d) T_total = %f;\n', l_iter, result_leader.T_opt);

    rate_k = result_leader.rate_k;

    rate_k_over_l(:, l_iter) = result_leader.rate_k;
    bandwidth_k_over_l(:, l_iter) = result_leader.bandwidth_k;
    processing_freq_server_k_over_l(:, l_iter) = result_leader.processing_freq_server_k;
    T_total_over_l(l_iter) = result_leader.T_opt;
    
    %% Subgradient update
    beta_opt_k = compression_ratio_follower_vec(lambda_k, sim_env, sim_param, sim_setting);
    beta_opt_func = @(x, k) compression_ratio_follower_single(x, k, sim_env, sim_param, sim_setting);
    
    mu_opt_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_env, sim_param, sim_setting);
    mu_opt_func = @(x, k) mu_transmission_follower_single(x, rate_k(k), k, sim_env, sim_param, sim_setting);
    
    lambda_k_over_l(:, :, l_iter+1) = update_lambda_all_followers(K, lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_env, sim_param, sim_setting);
    
    lambda_k = lambda_k_over_l(:,:,l_iter+1);
    if l_iter >= 5
        if mean(abs(diff(T_total_over_l(l_iter-4:l_iter)))) <= 1e-2
            break
        end
    end
end

%% Test centralized algorithm
res_alg_centralized = centralized_problem_minsum(K, sim_env, sim_param, sim_setting);

fprintf('Centralized:\nT_total = %f;\n', res_alg_centralized.T_opt);

%% Plot the simulation results over the iterations
fig_out = plot_se_results(T_total_over_l, bandwidth_k_over_l, lambda_k_over_l, l_iter, 1);
