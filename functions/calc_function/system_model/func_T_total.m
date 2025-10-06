function T_total_out = func_T_total(compression_ratio, processing_freq_server, rate_k, sim_struct)
%FUNC_T_TOTAL Calculate total system completion time
%   This function computes the total time required to complete the entire
%   data processing pipeline for all users. The total time includes
%   compression, transmission, and server processing times.
%
%   INPUT:
%   -> compression_ratio - Compression ratio for each user (Kx1 vector)
%   -> processing_freq_server - Server processing frequency for each user (Kx1 vector)
%   -> rate_k - Transmission rate for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing system parameters
%
%   OUTPUT:
%   -> T_total_out - Total completion time for each user (Kx1 vector) in seconds
%
%   FORMULA:
%   T_total_k = T_comp_k + T_trans_k + T_proc_k
%   where:
%   - T_comp_k is the compression time for user k
%   - T_trans_k is the transmission time for user k
%   - T_proc_k is the processing time for user k
%
%   NOTE: This represents the end-to-end latency for each user's data processing.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Calculate individual time components
    T_compression = func_T_compression(compression_ratio, sim_struct);
    T_transmission = func_T_transmission(compression_ratio, rate_k, sim_struct);
    T_processing = func_T_processing(processing_freq_server, sim_struct);
    
    % Calculate total completion time as sum of all components
    T_total_out = T_compression + T_transmission + T_processing;
end

