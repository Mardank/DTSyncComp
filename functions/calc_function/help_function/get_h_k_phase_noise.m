function [out_theta_k, out_noise_k] = get_h_k_phase_noise(sim_struct)
%GET_H_K_PHASE_NOISE Generate phase and noise of channel fading
%   INPUT:
%   -> sim_struct = struct containing the simulation parameters
%
%	OUTPUT:
%   -> out_theta_k = phase of the channel fading (KxMC_max_bound+1)
%   -> out_noise_k = noise of the channel fading (KxMC_max_bound+1)
%
%   NOTE: This documentation was enhanced using AI assistance.

    K = sim_struct.K;
    mc_iter_max = sim_struct.sim_setting.MC_max_bound+1;

    % Generate phase and noise of the channel
    out_theta_k = rand(K, mc_iter_max) * 2*pi; % Phase of the LOS part
    out_noise_k = randn(K, mc_iter_max, "like", 1i);
end

