function mu_out = mu_transmission_follower_vec(lambda_k, rate_k, sim_struct)
%MU_TRANSMISSION_FOLLOWER_VEC Calculate optimal auxiliary variables for all followers
%   This function computes the optimal values of the auxiliary variables μ
%   for all followers in the Stackelberg game. The auxiliary variables
%   are used to handle transmission time constraints in the optimization.
%   This vectorized version efficiently handles multiple users.
%
%   INPUT:
%   -> lambda_k - Dual variables for all users (Kx2 matrix)
%   -> rate_k - Communication rates for all users (Kx1 vector)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.Data_k: Data sizes for all users (Kx1)
%   
%   OUTPUT:
%   -> mu_out - Optimal auxiliary variables μ for all users (Kx1 vector)
%
%   FORMULA:
%   μ_k = sqrt(λ_k(2) * R_k / D_k)
%   where:
%   - λ_k(2) are the second dual variables for all users
%   - R_k are the communication rates for all users
%   - D_k are the data sizes for all users
%
%   NOTE: These auxiliary variables are used in the followers' optimization
%   to handle transmission time constraints across all users.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;
    
    % Calculate the optimal auxiliary variables μ for all users
    mu_out = sqrt(lambda_k(:, 2) .* rate_k./sim_env.Data_k);
end

