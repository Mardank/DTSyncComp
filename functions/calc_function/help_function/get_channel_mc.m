function [h_k_out, H_k_out] = get_channel_mc(sim_struct, mc_current)
%GET_CHANNEL_MC Extract channel fading and gain for specific Monte Carlo iteration
%   This function retrieves the pre-generated channel fading and computes
%   the corresponding channel gain for a specific Monte Carlo iteration.
%   The channel gain includes both small-scale fading and large-scale path loss.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing:
%                   channel_h_k: Pre-generated channel fading (K x MC_max_bound+1)
%                   sim_env.GU_pos: Ground user positions (3xK)
%                   sim_env.BS_pos: Base station position (3x1)
%   -> mc_current - Monte Carlo iteration index (scalar)
%
%   OUTPUT:
%   -> h_k_out - Channel fading coefficients (Kx1 vector)
%   -> H_k_out - Channel gain including path loss (Kx1 vector)
%
%   FORMULA:
%   H_k = sqrt(A_0) * d_k^(-α/2) * h_k
%   where:
%   - A_0 is the reference channel power
%   - d_k is the distance from user k to base station
%   - α is the path loss exponent
%   - h_k is the small-scale fading coefficient
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    sim_param = sim_struct.sim_param;

    % Extract pre-generated channel fading for the current Monte-Carlo iteration
    h_k_out = sim_struct.channel_h_k(1:sim_struct.K, mc_current);

    % Calculate the distance between each user and the base station
    distance_k = calc_distance_GU_BS(sim_struct);

    % Calculate the channel gain including path loss and fading
    % H_k = sqrt(A_0) * d_k^(-α/2) * h_k
    H_k_out = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k_out;
end

