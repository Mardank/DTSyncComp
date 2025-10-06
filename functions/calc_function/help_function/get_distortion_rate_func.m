function distortion_k_out = get_distortion_rate_func(compratio_k, sim_struct)
%GET_DISTORTION_RATE_FUNC Calculate distortion as a function of compression ratio
%   This function computes the distortion measure for each user based on their
%   compression ratio. The distortion is calculated using the rate-distortion
%   theory for Gaussian sources, where higher compression ratios lead to
%   increased distortion.
%
%   INPUT:
%   -> compratio_k - Compression ratio for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing parameters
%
%   OUTPUT:
%   -> distortion_k_out - Distortion measure for each user (Kx1 vector)
%
%   FORMULA:
%   D_k = σ_k² * (1 - 2^(2*H_k * (1/β_k - 1)))
%   where:
%   - σ_k is the standard deviation of user k's source
%   - H_k is the entropy of user k's source
%   - β_k is the compression ratio for user k
%
%   NOTE: This implements the rate-distortion bound for Gaussian sources
%   under lossy compression with compression ratio β_k.
%
%   NOTE: This documentation was enhanced using AI assistance.

sim_env = sim_struct.sim_env;
distortion_k_out = ones(sim_struct.K, 1);

% Calculate distortion for each user
for i = 1:sim_struct.K
    % Calculate the entropy of the Gaussian source for user i
    data_symbol_size_k = ceil(calc_entropy_gaussian(sim_env.std_source_k(i)));
    
    % Calculate distortion using rate-distortion theory
    % D = σ² * (1 - 2^(2*H * (1/β - 1)))
    distortion_k_out(i) = sim_env.std_source_k(i)^2 * (1 - 2^(2*data_symbol_size_k * (1/compratio_k(i) - 1)));
end

end

