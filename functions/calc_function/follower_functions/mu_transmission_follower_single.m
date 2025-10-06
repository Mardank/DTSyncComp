function mu_out = mu_transmission_follower_single(lambda_k, rate, k, sim_struct)
%MU_TRANSMISSION_FOLLOWER_SINGLE Calculate optimal auxiliary variable for single follower
%   This function computes the optimal value of the auxiliary variable μ
%   for a single follower in the Stackelberg game. The auxiliary variable
%   is used to handle transmission time constraints in the optimization.
%
%   INPUT:
%   -> lambda_k - Dual variables for user k (1x2 vector)
%   -> rate - Communication rate for user k (scalar)
%   -> k - User index (scalar)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.Data_k: Data size for user k
%   
%   OUTPUT:
%   -> mu_out - Optimal auxiliary variable μ for user k (scalar)
%
%   FORMULA:
%   μ_k = sqrt(λ_k(2) * R_k / D_k)
%   where:
%   - λ_k(2) is the second dual variable for user k
%   - R_k is the communication rate for user k
%   - D_k is the data size for user k
%
%   NOTE: This auxiliary variable is used in the follower's optimization
%   to handle transmission time constraints.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;

    % Calculate the optimal auxiliary variable μ for user k
    mu_out = sqrt(lambda_k(2) .* rate./sim_env.Data_k(k));
end

