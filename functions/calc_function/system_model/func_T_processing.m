function T_processing_out  = func_T_processing(processing_freq_server, sim_struct)
%FUNC_T_PROCESSING Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    sim_env = sim_struct.sim_env;

    T_processing_out = sim_env.Data_k .* sim_env.complexity_k ./ processing_freq_server;

end

