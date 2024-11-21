function compression_ratio_out = compression_ratio_follower_vec(lambda_k, sim_struct)
%COMPRESSION_RATIO_FOLLOWER_VEC Calculated the optimal compression ratio
% of a all followers based on the dual variable lambda
%   INPUT:
%   -> lambda = dual variable of size (Kx2)
%   -> sim_struct = struct containing the simulation parameters
%   
%	OUTPUT:
%   -> compression_ratio_out = optimal compression ratio of all followers

    sim_param = sim_struct.sim_param;
    sim_env = sim_struct.sim_env;

    % Calculate the optimal compression ratio
    compression_ratio_out = 1/sim_param.compression_alg_const ...
        .* log(sim_env.compression_freq_k ./ (sim_param.compression_alg_const * sim_env.Data_k) ...
        .* sum(lambda_k, 2));

    % Make sure the compressenratio is below the maximum compresion ratio
    compression_ratio_out = min(compression_ratio_out, sim_env.compression_ratio_max_k);
end

