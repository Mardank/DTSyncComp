function T_processing_out  = func_T_processing(processing_freq_server, sim_struct)
%FUNC_T_PROCESSING Calculate server processing time for each user
%   This function computes the time required for the server to process
%   the data for each user. The processing time depends on the data size,
%   computational complexity, and server processing frequency.
%
%   INPUT:
%   -> processing_freq_server - Server processing frequency for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.Data_k: Data size for each user (Kx1)
%                   sim_env.complexity_k: Computational complexity for each user (Kx1)
%
%   OUTPUT:
%   -> T_processing_out - Processing time for each user (Kx1 vector) in seconds
%
%   FORMULA:
%   T_proc_k = (Data_k * C_k) / f_proc_k
%   where:
%   - Data_k is the data size for user k
%   - C_k is the computational complexity for user k
%   - f_proc_k is the server processing frequency for user k
%
%   NOTE: This represents the time spent on server-side data processing.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;

    % Calculate processing time: (Data size * Complexity) / Processing frequency
    T_processing_out = sim_env.Data_k .* sim_env.complexity_k ./ processing_freq_server;

end

