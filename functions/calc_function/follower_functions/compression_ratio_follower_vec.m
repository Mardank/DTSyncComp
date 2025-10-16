function compression_ratio_out = compression_ratio_follower_vec(lambda_k, sim_struct)
%COMPRESSION_RATIO_FOLLOWER_VEC Calculate optimal compression ratios for all followers
%   This function computes the optimal compression ratios for all followers
%   in the Stackelberg game based on the dual variables from the Lagrange
%   optimization. This vectorized version efficiently handles multiple users.
%
%   INPUT:
%   -> lambda_k - Dual variables for all users (Kx2 matrix)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.compression_freq_k: Compression frequencies (Kx1)
%                   sim_env.Data_k: Data sizes (Kx1)
%                   sim_env.compression_ratio_max_k: Maximum compression ratios (Kx1)
%                   sim_param.compression_alg_const: Algorithm complexity constant
%   
%   OUTPUT:
%   -> compression_ratio_out - Optimal compression ratios for all users (Kx1 vector)
%
%   FORMULA:
%   β_k = (1/C) * log(f_k / (C * D_k) * sum(λ_k, 2))
%   where:
%   - C is the compression algorithm constant
%   - f_k are the compression frequencies for all users
%   - D_k are the data sizes for all users
%   - λ_k are the dual variables for all users
%
%   NOTE: This implements the followers' optimal responses in the Stackelberg
%   game for compression ratio optimization across all users.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_param = sim_struct.sim_param;
    sim_env = sim_struct.sim_env;

    % Calculate the optimal compression ratios for all users
    compression_ratio_out = 1/sim_param.compression_alg_const ...
        .* log(sim_env.compression_freq_k ./ (sim_param.compression_alg_const * sim_env.Data_k) ...
        .* sum(lambda_k, 2));
    
    % Ensure compression ratios do not exceed maximum allowed values
    compression_ratio_out = min(compression_ratio_out, sim_env.compression_ratio_max_k);
    
    % Check if partial compression is enabled and set non-compressing sensors to 1
    if sim_struct.sim_setting.allow_partial_compression && isfield(sim_env, 'compression_participants')
        % Set compression ratio to 1 for sensors that don't perform compression
        compression_ratio_out(~sim_env.compression_participants) = 1;
    end
end

