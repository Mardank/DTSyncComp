function compression_ratio_out = compression_ratio_follower_single(lambda, k, sim_struct)
%COMPRESSION_RATIO_FOLLOWER_SINGLE Calculate optimal compression ratio for single follower
%   This function computes the optimal compression ratio for a single follower
%   in the Stackelberg game based on the dual variables from the Lagrange
%   optimization. The compression ratio balances compression time and data rate.
%
%   INPUT:
%   -> lambda - Dual variables for constraints (1x2 vector)
%   -> k - User index (scalar)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.compression_freq_k: Compression frequency for user k
%                   sim_env.Data_k: Data size for user k
%                   sim_env.compression_ratio_max_k: Maximum compression ratio for user k
%                   sim_param.compression_alg_const: Algorithm complexity constant
%   
%   OUTPUT:
%   -> compression_ratio_out - Optimal compression ratio for user k (scalar)
%
%   FORMULA:
%   β_k = (1/C) * log(f_k / (C * D_k) * sum(λ_k))
%   where:
%   - C is the compression algorithm constant
%   - f_k is the compression frequency for user k
%   - D_k is the data size for user k
%   - λ_k are the dual variables for user k
%
%   NOTE: This implements the follower's optimal response in the Stackelberg
%   game for compression ratio optimization.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;
    
    % Calculate the optimal compression ratio using dual variables
    compression_ratio_out = 1/sim_param.compression_alg_const ...
        .* log(sim_env.compression_freq_k(k) ./ (sim_param.compression_alg_const * sim_env.Data_k(k)) ...
        .* sum(lambda));
    
    % Ensure compression ratio does not exceed maximum allowed value
    compression_ratio_out = min(compression_ratio_out, sim_env.compression_ratio_max_k(k));
    
    % Check if partial compression is enabled and if this sensor doesn't perform compression
    if sim_struct.sim_setting.allow_partial_compression && isfield(sim_env, 'compression_participants') && ~sim_env.compression_participants(k)
        % Sensor doesn't perform compression, set ratio to 1 (no compression)
        compression_ratio_out = 1;
    end
end

