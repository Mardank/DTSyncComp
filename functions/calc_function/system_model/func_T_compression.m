function T_compression_out = func_T_compression(compression_ratio, sim_struct)
%FUNC_T_COMPRESSION Summary of this function goes here
%   Detailed explanation goes here

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;

    T_compression_out = sim_env.Data_k / sim_env.compression_freq_k * func_compression_complexity(compression_ratio, sim_param);
end

