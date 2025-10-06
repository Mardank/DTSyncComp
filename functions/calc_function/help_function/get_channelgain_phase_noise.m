function h_k_out = get_channelgain_phase_noise(theta_k, noise_k, sim_struct)
%GET_CHANNELGAIN_PHASE_NOISE Calculates the channel fading based on phase
%and noise values
%   INPUT:
%   -> theta_k = given phase of the channel fading
%   -> noise_k = given noise of the channel fading
%   -> sim_struct = struct containing the simulation parameters
%
%	OUTPUT:
%   -> h_k_out = complex channel fading based of the given phase and noise
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    K = sim_struct.K;
    mc_iter_max = sim_struct.sim_setting.MC_max_bound+1;

    % Energy ratio between line-of-sight (LOS) and non-LOS (NLOS) components
    kappa_m = sim_struct.sim_param.kappa_m; 
    % Standard deviation from the simulation parameters
    std_fading_sigma = sim_struct.sim_param.std_fading; 
    
    % ==> Fading of the channel
    sigma_access_k = ones(K, mc_iter_max) * std_fading_sigma; 
    theta_access_k = theta_k; % Phase of the LOS part

    h_k_out = sqrt(kappa_m /(kappa_m + 1)) * sigma_access_k .* exp(1i * theta_access_k) ...
		    + sqrt(1/(kappa_m + 1)) * noise_k .* sigma_access_k;

end

