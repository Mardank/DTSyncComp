function h_access_k_out = calc_h_channel(K, sim_param)
%GET_H_ACCESS_CHANNEL Fading of the channels
    
    % Energy ratio between line-of-sight (LOS) and non-LOS (NLOS) components
    kappa_m = sim_param.kappa_m; 
    % Standard deviation from the simulation parameters
    std_acces_sigma = sim_param.std_acces_sigma; 
    
    % ==> Fading of the access channel
    sigma_access_k = ones(K, 1) * std_acces_sigma; 
    theta_access_k = rand(K, 1) * 2*pi; % Phase of the LOS part
    h_access_k_out = sqrt(kappa_m /(kappa_m + 1)) * sigma_access_k .* exp(1i * theta_access_k) ...
		    + sqrt(1/(kappa_m + 1)) * randn(K, 1, "like", 1i) .* sigma_access_k;
end

