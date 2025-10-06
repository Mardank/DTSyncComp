function h_k_out = calc_h_channel(K, sim_param)
%CALC_H_CHANNEL Calculate complex channel fading for each user
%   This function generates complex channel fading coefficients for K users
%   using a Rician fading model. The model includes both line-of-sight (LOS)
%   and non-line-of-sight (NLOS) components with configurable energy ratio.
%
%   INPUT:
%   -> K - Number of users/sensors (scalar)
%   -> sim_param - Simulation parameters structure containing:
%                  kappa_m: Energy ratio between LOS and NLOS components
%                  std_fading: Standard deviation of fading
%
%   OUTPUT:
%   -> h_k_out - Complex channel fading coefficients (Kx1 vector)
%
%   RICIAN FADING MODEL:
%   h_k = sqrt(κ/(κ+1)) * σ * exp(jθ) + sqrt(1/(κ+1)) * n * σ
%   where:
%   - κ (kappa_m) is the Rician K-factor (LOS/NLOS energy ratio)
%   - σ (std_fading) is the standard deviation
%   - θ is uniformly distributed phase [0, 2π]
%   - n is complex Gaussian noise CN(0,1)
%
%   NOTE: Higher kappa_m values indicate stronger LOS component.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    % Energy ratio between line-of-sight (LOS) and non-LOS (NLOS) components
    kappa_m = sim_param.kappa_m; 

    % Standard deviation from the simulation parameters
    std_fading_sigma = sim_param.std_fading; 
    
    % Generate channel fading using Rician model
    sigma_k = ones(K, 1) * std_fading_sigma;  % Standard deviation for each user
    theta_k = rand(K, 1) * 2*pi;              % Random phase for LOS component
    
    % Rician fading: LOS component + NLOS component
    h_k_out = sqrt(kappa_m /(kappa_m + 1)) * sigma_k .* exp(1i * theta_k) ...  % LOS
		    + sqrt(1/(kappa_m + 1)) * randn(K, 1, "like", 1i) .* sigma_k;      % NLOS
end

