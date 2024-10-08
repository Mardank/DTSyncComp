function T_processing_out  = func_T_processing(processing_freq_server, sim_env)
%FUNC_T_PROCESSING Summary of this function goes here
%   Detailed explanation goes here

    T_processing_out = sim_env.Data_k .* sim_env.complexity_k ./ processing_freq_server;

end

