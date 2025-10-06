function out_put_h_k = gen_h_channels(K, sim_param, mc_iter_max)
%GEN_H_CHANNELS Generate channel fading coefficients for Monte Carlo simulations
%   This function pre-generates channel fading coefficients for all Monte Carlo
%   iterations. Each iteration uses the Rician fading model to generate
%   realistic channel conditions for wireless communication simulations.
%
%   INPUT:
%   -> K - Number of users (scalar)
%   -> sim_param - Simulation parameters containing:
%                  kappa_m: Rician K-factor (LOS/NLOS energy ratio)
%                  std_fading: Standard deviation of fading
%   -> mc_iter_max - Maximum number of Monte Carlo iterations (scalar)
%
%   OUTPUT:
%   -> out_put_h_k - Channel fading coefficients (K x mc_iter_max matrix)
%                    Each column represents one Monte Carlo iteration
%                    Each row represents one user's channel fading
%
%   NOTE: This function pre-generates all channel realizations to ensure
%   consistent Monte Carlo simulations and efficient computation.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Pre-allocate output matrix
    out_put_h_k = zeros(K, mc_iter_max);
    
    % Generate channel fading for each Monte Carlo iteration
    for i = 1:mc_iter_max
        out_put_h_k(:, i) = calc_h_channel(K, sim_param);
    end
end