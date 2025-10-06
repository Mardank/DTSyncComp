function data_k_out = get_data_k(K, std_source_k, num_source_symbols_k)
%GET_DATA_K Calculate data size for each user based on source characteristics
%   This function computes the total data size for each user based on the
%   number of source symbols and their entropy. The data size represents
%   the amount of information that needs to be transmitted and processed.
%
%   INPUT:
%   -> K - Number of users (scalar)
%   -> std_source_k - Standard deviation of Gaussian source for each user (Kx1)
%   -> num_source_symbols_k - Number of source symbols for each user (Kx1)
%
%   OUTPUT:
%   -> data_k_out - Total data size for each user in bits (Kx1 vector)
%
%   FORMULA:
%   Data_k = num_symbols_k * ceil(H(X_k))
%   where:
%   - num_symbols_k is the number of source symbols for user k
%   - H(X_k) is the entropy of user k's Gaussian source
%   - ceil() ensures integer number of bits
%
%   NOTE: This represents the theoretical minimum data size for
%   lossless compression of the Gaussian sources.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Initialize output vector
data_k_out = ones(K, 1);

% Calculate data size for each user
for i = 1:K
    % Data size = Number of symbols * Entropy (rounded up to integer bits)
    data_k_out(i) = num_source_symbols_k(i) .* ceil(calc_entropy_gaussian(std_source_k(i)));
end

end

