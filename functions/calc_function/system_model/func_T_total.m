function T_total_out = func_T_total(compression_ratio, processing_freq_server, rate_k, sim_struct)
%FUNC_T_TOTAL Summary of this function goes here
%   Detailed explanation goes here

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;

    T_compression = func_T_compression(compression_ratio, sim_param, sim_env);
    T_transmission = func_T_transmission(compression_ratio, rate_k, sim_env);
    T_processing = func_T_processing(processing_freq_server, sim_env);
    
    T_total_out = T_compression + T_transmission + T_processing;
end

