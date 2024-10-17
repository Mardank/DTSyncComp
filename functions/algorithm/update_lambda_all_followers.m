function lambda_next_out = update_lambda_all_followers(K, lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_env, sim_param, sim_setting)
%UPDATE_LAMBDA_ALL_FOLLOWERS Summary of this function goes here
%   Detailed explanation goes here
    
    lambda_next_out = zeros(K, 2);
    
    for k_iter = 1:K 
        lambda_k_init = lambda_k(k_iter, :).';
        rate = rate_k(k_iter);
    
        subgradient_follower_func = @(x) subgradient_follower(beta_opt_func(x, k_iter), mu_opt_func(x, k_iter));
    
        lagrange_follower_func = @(x) lagrange_follower(beta_opt_func(x, k_iter), mu_opt_func(x, k_iter), ...
            rate, x, k_iter, sim_env, sim_param);
        
        % result_gradient_acsent = follower_gradient_ascent(lagrange_follower_func, subgradient_follower_func, ...
        %     lambda_init, k_iter, sim_env, sim_param, sim_setting);
        
        lambda_k_next = follower_gradient_update(lagrange_follower_func, subgradient_follower_func, lambda_k_init, k_iter, ...
            sim_env, sim_param, sim_setting);
        
        lambda_next_out(k_iter, :) = lambda_k_next;
    end
    
end

