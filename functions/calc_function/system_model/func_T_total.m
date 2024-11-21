function T_total_out = func_T_total(compression_ratio, processing_freq_server, rate_k, sim_struct)
%FUNC_T_TOTAL Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    T_compression = func_T_compression(compression_ratio, sim_struct);
    T_transmission = func_T_transmission(compression_ratio, rate_k, sim_struct);
    T_processing = func_T_processing(processing_freq_server, sim_struct);
    
    T_total_out = T_compression + T_transmission + T_processing;
end

