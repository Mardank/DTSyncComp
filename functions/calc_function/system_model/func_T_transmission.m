function T_transmission_out = func_T_transmission(compression_ratio, bandwidth_k, sim_struct)
%FUNC_T_TRANSMISSION Calculate transmission time for each user
%   This function computes the time required to transmit compressed data
%   for each user over the wireless channel. The transmission time depends
%   on the data size, achievable rate, and compression ratio.
%
%   INPUT:
%   -> compression_ratio - Compression ratio for each user (Kx1 vector)
%   -> bandwidth_k - Bandwidth allocation for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing:
%                   sim_env.Data_k: Data size for each user (Kx1)
%
%   OUTPUT:
%   -> T_transmission_out - Transmission time for each user (Kx1 vector) in seconds
%
%   FORMULA:
%   T_trans_k = Data_k / (R_k * β_k)
%   where:
%   - Data_k is the data size for user k
%   - R_k is the achievable transmission rate for user k
%   - β_k is the compression ratio for user k
%
%   ACHIEVABLE RATE:
%   R_k = -rel_entr(B_k, B_k + c_k) / log(2)
%   where B_k is the bandwidth and c_k is the channel constant
%
%   NOTE: This represents the time spent transmitting compressed data over the channel.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_env = sim_struct.sim_env;

    % Calculate channel-dependent constant for achievable rate
    c_k = get_c_k(sim_struct);
    
    % Calculate achievable transmission rate using relative entropy
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

    % Calculate transmission time: Data size / (Rate * Compression ratio)
    T_transmission_out = sim_env.Data_k ./ (rate_k .* compression_ratio);
end

