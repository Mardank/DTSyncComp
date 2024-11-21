function h_k_out = calc_h_channel(K, sim_param)
%CALC_H_CHANNEL Calculate the channel fading for each sensor
%   INPUT:
%   -> K = the number of sensors
%   -> sim_struct = struct containing the simulation parameters
%
%   OUTPUT
%   -> h_k_out = Complex channel fading K
    
    % Energy ratio between line-of-sight (LOS) and non-LOS (NLOS) components
    kappa_m = sim_param.kappa_m; 

    % Standard deviation from the simulation parameters
    std_acces_sigma = sim_param.std_acces_sigma; 
    
    % Calculate the fading of the channel
    sigma_k = ones(K, 1) * std_acces_sigma;
    theta_k = rand(K, 1) * 2*pi; % Phase of the LOS part
    h_k_out = sqrt(kappa_m /(kappa_m + 1)) * sigma_k .* exp(1i * theta_k) ...
		    + sqrt(1/(kappa_m + 1)) * randn(K, 1, "like", 1i) .* sigma_k;
end

