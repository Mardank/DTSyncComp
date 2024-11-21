function compression_ratio_out = compression_ratio_follower_single(lambda, k, sim_struct)
%COMPRESSION_RATIO_FOLLOWER_SINGLE Calculated the optimal compression ratio
% of a single follower based on the dual variable lambda
%   INPUT:
%   -> lambda = dual variable of size (1x2)
%   -> k = the number of the user
%   -> sim_struct = struct containing the simulation parameters
%   
%	OUTPUT:
%   -> compression_ratio_out = optimal compression ratio of the follower k

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;
    
    % Calculate the optimal compression ratio
    compression_ratio_out = 1/sim_param.compression_alg_const ...
        .* log(sim_env.compression_freq_k(k) ./ (sim_param.compression_alg_const * sim_env.Data_k(k)) ...
        .* sum(lambda));
    
    % Make sure the compressenratio is below the maximum compresion ratio
    compression_ratio_out = min(compression_ratio_out, sim_env.compression_ratio_max_k(k));
end

