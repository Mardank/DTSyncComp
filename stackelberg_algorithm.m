% close all
clear

K = 3;
L = 499;

rng(2)

% Load the system structures
sim_param = get_param_struct();
sim_env = get_env_struct(K, sim_param);
sim_setting = get_setting_struct();

dim_lambda_k = 2;

lambda_init = [25, 5; 4, 60; 30, 30] ;
lambda_k = lambda_init .* ones(K, 1);

lambda_k_over_l = zeros(K, dim_lambda_k, L+1);
lambda_k_over_l(:, :, 1) = lambda_k;

T_total_over_l = zeros(1, L);

rate_k_over_l = zeros(K, L);
bandwidth_k_over_l = zeros(K, L);
processing_freq_server_k_over_l = zeros(K, L);

% Iterative 
for l_iter = 1:L
    result_leader = leader_opt_problem(K, lambda_k, sim_env, sim_param, sim_setting);
    
    fprintf('(l = %d) T_total = %f;\n', l_iter, result_leader.T_opt);

    rate_k = result_leader.rate_k;

    rate_k_over_l(:, l_iter) = result_leader.rate_k;
    bandwidth_k_over_l(:, l_iter) = result_leader.bandwidth_k;
    processing_freq_server_k_over_l(:, l_iter) = result_leader.processing_freq_server_k;
    T_total_over_l(l_iter) = result_leader.T_opt;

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
end

diff_T_total = abs(diff(T_total_over_l));

figure(1)
subplot(3,2,1)
grid on
semilogy(1:L, T_total_over_l)
subplot(3,2,2)
grid on
semilogy(1:L-1, diff_T_total)

diff_bandwidth = diff(bandwidth_k_over_l, [], 2);

subplot(3,2,3)
grid on
plot(1:L, bandwidth_k_over_l)
subplot(3,2,4)
grid on
plot(1:L-1, diff_bandwidth)

diff_lambda_k = abs(diff(squeeze(lambda_k_over_l(:, 2, :)), [], 2));

subplot(3,2,5)
grid on
semilogy(1:L+1, squeeze(lambda_k_over_l(:, 2, :)))
subplot(3,2,6)
grid on
semilogy(1:L, diff_lambda_k)

