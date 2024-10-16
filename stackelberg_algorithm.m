% close all
clear

% rng(2, 'twister')

K = 4;
L = 20;

% Load the system structures
sim_param = get_param_struct();
sim_env = get_env_struct(K, sim_param);
sim_setting = get_setting_struct();

% sim_env.Data_k = sim_env.Data_k .* rand(K, 1) * 2;
% sim_env.complexity_k = sim_env.complexity_k .* rand(K, 1) * 2;
% sim_env.compression_freq_k = sim_env.compression_freq_k .* rand(K, 1) * 2;
% sim_env.P_kmax = sim_env.P_kmax .* rand(K, 1) * 2 + 0.01;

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
    result_leader = leader_opt_problem(K, lambda_k, sim_env, sim_param, sim_setting);
    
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
    
    for k_iter = 1:K 
        lambda_init = lambda_k(k_iter, :).';
        rate = rate_k(k_iter);
    
        subgradient_follower_func = @(x) subgradient_follower(beta_opt_func(x, k_iter), mu_opt_func(x, k_iter));
    
        lagrange_follower_func = @(x) lagrange_follower(beta_opt_func(x, k_iter), mu_opt_func(x, k_iter), ...
            rate, x, k_iter, sim_env, sim_param);
        
        % result_gradient_acsent = follower_gradient_ascent(lagrange_follower_func, subgradient_follower_func, ...
        %     lambda_init, k_iter, sim_env, sim_param, sim_setting);
        
        lambda_next = follower_gradient_update(lagrange_follower_func, subgradient_follower_func, lambda_init, k_iter, ...
            sim_env, sim_param, sim_setting);
        
        lambda_k_over_l(k_iter, :, l_iter+1) = lambda_next;
    end
    
    lambda_k = lambda_k_over_l(:,:,l_iter+1);
    if l_iter >= 5
        if mean(abs(diff(T_total_over_l(l_iter-4:l_iter)))) <= 1e-2
            break
        end
    end
end

%% Test centralized algorithm
res_alg_centralized = centralized_problem(K, sim_env, sim_param, sim_setting);

fprintf('Centralized:\nT_total = %f;\n', res_alg_centralized.T_opt);

%% Plot total time
figure(1)

diff_T_total = abs(diff(T_total_over_l(1:l_iter)));

subplot(3,2,1)
start_L = 1;
semilogy(start_L:l_iter, T_total_over_l(start_L:l_iter))
grid on
xlabel('iteration l', 'Interpreter', 'latex')
ylabel('Total time: $T_{total}^{(l)}$ [s]', 'Interpreter', 'latex')
title('Total synchronization time over the iteration index l')

subplot(3,2,2)
semilogy(1:l_iter-1, diff_T_total)
grid on
xlabel('iteration l', 'Interpreter', 'latex')
ylabel('$\Delta T_{total}^{(l)}$ [s]', 'Interpreter', 'latex')
title('Difference in the total time between two iterations')

%% Plot bandwidth
diff_bandwidth = diff(bandwidth_k_over_l(:, 1:l_iter), [], 2);

subplot(3,2,3)
plot(1:l_iter, bandwidth_k_over_l(:, 1:l_iter))
grid on
xlabel('iteration l', 'Interpreter', 'latex')
ylabel('Bandwidth $b_k^{(l)}$ [Hz]', 'Interpreter', 'latex')
title('Bandwidth over the iteration index l')

subplot(3,2,4)
plot(1:l_iter-1, diff_bandwidth)
grid on
xlabel('iteration l', 'Interpreter', 'latex')
ylabel('$\Delta b_k^{(l)}$ [Hz]', 'Interpreter', 'latex')
title('Difference in the bandwidth between two iterations')

%% Plot 
diff_lambda_k = abs(diff(squeeze(lambda_k_over_l(:, 2, 1:l_iter+1)), [], 2));

subplot(3,2,5)
semilogy(1:l_iter+1, squeeze(lambda_k_over_l(:, 2, 1:l_iter+1)))
grid on
xlabel('iteration l', 'Interpreter', 'latex')
ylabel('Dual variable: $\lambda_{k,2}^{(l)}$', 'Interpreter', 'latex')
title('Dual variables over the iteration index l')

subplot(3,2,6)
semilogy(1:l_iter, diff_lambda_k)
grid on
xlabel('iteration l', 'Interpreter', 'latex')
ylabel('$\Delta \lambda_{k,2}^{(l)}$', 'Interpreter', 'latex')
title('Difference in the dual variables between two iterations')

diff_rate_k = diff(rate_k_over_l, [], 2);