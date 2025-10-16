function lambda_next_out = update_lambda_subset_followers(lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_struct, compression_participants)
%UPDATE_LAMBDA_SUBSET_FOLLOWERS Update dual variables only for followers that perform compression
%   This function updates the dual variables (λ) only for followers that are
%   participating in data compression, using gradient ascent optimization.
%   Followers that don't perform compression keep their current dual variables.
%
%   INPUT:
%   -> lambda_k - Current dual variables for all users (Kx2 matrix)
%   -> rate_k - Current communication rates for all users (Kx1 vector)
%   -> beta_opt_func - Function handle for optimal compression ratio calculation
%   -> mu_opt_func - Function handle for optimal auxiliary variable calculation
%   -> sim_struct - Simulation structure containing:
%                   K: Number of users
%                   sim_setting: Simulation settings
%   -> compression_participants - Boolean vector indicating which sensors perform compression (Kx1 vector)
%
%   OUTPUT:
%   -> lambda_next_out - Updated dual variables for all users (Kx2 matrix)
%                        Only compression participants are updated, others remain unchanged
%
%   ALGORITHM:
%   1. Initialize output with current dual variables
%   2. For each user k that performs compression:
%      a. Extract current dual variables and communication rate
%      b. Create subgradient function based on optimal responses
%      c. Create Lagrange function for the follower
%      d. Update dual variables using gradient ascent
%   3. Return updated dual variables (only compression participants updated)
%
%   NOTE: This implements selective dual variable updates in the Stackelberg
%   game optimization, where only compression-performing followers have their
%   dual variables updated based on their optimal responses.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    K = sim_struct.K;

    % Initialize output matrix with current dual variables (no changes by default)
    lambda_next_out = lambda_k;
    
    % Update dual variables only for followers that perform compression
    for k_iter = 1:K 
        % Only update if this sensor performs compression
        if sim_struct.sim_setting.allow_partial_compression && compression_participants(k_iter)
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
        % If sensor doesn't perform compression, lambda_next_out(k_iter, :) remains unchanged
    end
    
end
