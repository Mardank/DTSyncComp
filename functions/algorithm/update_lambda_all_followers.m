function lambda_next_out = update_lambda_all_followers(lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_struct)
%UPDATE_LAMBDA_ALL_FOLLOWERS Update dual variables for all followers using gradient ascent
%   This function updates the dual variables (λ) for all followers in the
%   Stackelberg game using gradient ascent optimization. It iteratively
%   optimizes the dual variables for each follower based on their optimal
%   responses and current communication rates.
%
%   INPUT:
%   -> lambda_k - Current dual variables for all users (Kx2 matrix)
%   -> rate_k - Current communication rates for all users (Kx1 vector)
%   -> beta_opt_func - Function handle for optimal compression ratio calculation
%   -> mu_opt_func - Function handle for optimal auxiliary variable calculation
%   -> sim_struct - Simulation structure containing:
%                   K: Number of users
%                   sim_setting: Simulation settings
%
%   OUTPUT:
%   -> lambda_next_out - Updated dual variables for all users (Kx2 matrix)
%
%   ALGORITHM:
%   1. For each user k:
%      a. Extract current dual variables and communication rate
%      b. Create subgradient function based on optimal responses
%      c. Create Lagrange function for the follower
%      d. Update dual variables using gradient ascent
%   2. Return updated dual variables for all users
%
%   NOTE: This implements the dual variable update step in the Stackelberg
%   game optimization, where each follower's dual variables are updated
%   based on their optimal responses to the current system state.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    K = sim_struct.K;

    % Initialize output matrix for updated dual variables
    lambda_next_out = zeros(K, 2);
    
    % Update dual variables for each follower individually
    for k_iter = 1:K 
        % Extract current dual variables and communication rate for user k
        lambda_k_init = lambda_k(k_iter, :).';
        rate = rate_k(k_iter);
    
        % Create subgradient function for user k based on optimal responses
        subgradient_follower_func = @(x) subgradient_follower(beta_opt_func(x, k_iter), mu_opt_func(x, k_iter));
    
        % Create Lagrange function for user k based on optimal responses
        lagrange_follower_func = @(x) lagrange_follower(beta_opt_func(x, k_iter), mu_opt_func(x, k_iter), ...
            rate, x, k_iter, sim_struct);
        
        % Update dual variables for user k using gradient ascent
        lambda_k_next = follower_gradient_update(lagrange_follower_func, subgradient_follower_func, ...
            lambda_k_init, sim_struct);
        
        % Store updated dual variables for user k
        lambda_next_out(k_iter, :) = lambda_k_next;
    end
    
end

