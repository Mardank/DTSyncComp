function rate_k_out = get_rate_compressionratio(compression_ratio_k, sim_struct)
%GET_RATE_COMPRESSIONRATIO Calculate transmission rate based on compression ratio
%   This function computes the transmission rate for each user based on their
%   compression ratio. The rate is calculated as the ratio of data size to
%   the compressed data size, accounting for the number of source symbols.
%
%   INPUT:
%   -> compression_ratio_k - Compression ratio for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing data parameters
%
%   OUTPUT:
%   -> rate_k_out - Transmission rate for each user in bits/symbol (Kx1 vector)
%
%   FORMULA:
%   R_k = Data_k / (num_source_symbols_k * β_k)
%   where:
%   - Data_k is the total data size for user k
%   - num_source_symbols_k is the number of source symbols for user k
%   - β_k is the compression ratio for user k
%
%   NOTE: This represents the effective transmission rate after compression.
%   Higher compression ratios result in lower transmission rates.
%
%   NOTE: This documentation was enhanced using AI assistance.

sim_env = sim_struct.sim_env;
rate_k_out = ones(sim_struct.K, 1);

% Calculate transmission rate for each user
for i = 1:sim_struct.K
    % Rate = Data size / (Number of symbols * Compression ratio)
    rate_k_out(i) = sim_env.Data_k(i)/(sim_env.num_source_symbols_k(i) * compression_ratio_k(i));
end

end

