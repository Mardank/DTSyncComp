function compression_ratio_out = compression_ratio_follower_single(lambda, k, sim_struct)
%COMPRESSION_RATIO_FOLLOWER Summary of this function goes here
%   Detailed explanation goes here

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;
    
    compression_ratio_out = 1/sim_param.compression_alg_const ...
        .* log(sim_env.compression_freq_k(k) ./ (sim_param.compression_alg_const * sim_env.Data_k(k)) ...
        .* sum(lambda));

    compression_ratio_out = min(compression_ratio_out, sim_env.compression_ratio_max_k(k));
end

