function T_compression_out = func_T_compression(compression_ratio, sim_struct)
%FUNC_T_COMPRESSION Calculate compression time for each user
%   This function computes the time required to compress data for each user
%   based on their compression ratio. The compression time depends on the
%   data size, compression frequency, and algorithm complexity.
%
%   INPUT:
%   -> compression_ratio - Compression ratio for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.Data_k: Data size for each user (Kx1)
%                   sim_env.compression_freq_k: Compression frequency for each user (Kx1)
%
%   OUTPUT:
%   -> T_compression_out - Compression time for each user (Kx1 vector) in seconds
%
%   FORMULA:
%   T_comp_k = (Data_k / f_comp_k) * η_k
%   where:
%   - Data_k is the data size for user k
%   - f_comp_k is the compression frequency for user k
%   - η_k is the compression complexity for user k
%
%   NOTE: This represents the time spent on data compression before transmission.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;

    % Calculate compression time: Data size / Compression frequency * Complexity
    T_compression_out = sim_env.Data_k ./ sim_env.compression_freq_k .* func_compression_complexity(compression_ratio, sim_struct);
end

