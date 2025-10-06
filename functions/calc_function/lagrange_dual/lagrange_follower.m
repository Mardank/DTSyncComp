function lagrange_out = lagrange_follower(compression_ratio, mu_transmission, rate, lambda, k, sim_struct)
%LAGRANGE_FOLLOWER Calculate follower's Lagrange function for optimization
%   This function computes the Lagrange function for the follower's optimization
%   problem in the Stackelberg game. It combines the objective function with
%   the constraint terms weighted by dual variables.
%
%   INPUT:
%   -> compression_ratio - Compression ratio for user k (scalar)
%   -> mu_transmission - Auxiliary variable for transmission (scalar)
%   -> rate - Achievable communication rate for user k (scalar)
%   -> lambda - Dual variables for constraints (2x1 vector)
%   -> k - User index (scalar)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.Data_k: Data size for user k
%                   sim_env.compression_freq_k: Compression frequency for user k
%                   sim_param.compression_alg_const: Algorithm complexity constant
%
%   OUTPUT:
%   -> lagrange_out - Value of the Lagrange function (scalar)
%
%   FORMULA:
%   L = f_time + λ^T * g_subgradient
%   where:
%   f_time = (Data_k/f_comp_k) * exp(β * C) + (Data_k/R) * μ
%   g_subgradient = [1 - β; 1/μ - β]
%
%   NOTE: This implements the Lagrangian for the follower's optimization
%   problem with compression and transmission constraints.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;
    
    % Calculate the follower's objective function (total time)
    % f_time = compression_time + transmission_time
    f_time = sim_env.Data_k(k) / sim_env.compression_freq_k(k) * exp(compression_ratio .* sim_param.compression_alg_const) ...
        + sim_env.Data_k(k)/rate .* mu_transmission;

    % Calculate the subgradient for constraint terms
    g_subgradient = subgradient_follower(compression_ratio, mu_transmission);
    
    % Calculate the complete Lagrange function
    % L = objective + dual_variables^T * constraints
    lagrange_out = f_time + lambda.' * g_subgradient; 
end

