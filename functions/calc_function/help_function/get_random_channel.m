function [h_k_out, H_k_out] = get_random_channel(sim_struct)
%GET_RANDOM_CHANNEL Generate random channel fading and gain for all users
%   This function creates new random channel realizations for all K users,
%   including both small-scale fading and large-scale path loss. This is
%   typically used for generating fresh channel conditions during simulations.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing:
%                   K: Number of users
%                   sim_env.GU_pos: Ground user positions (3xK)
%                   sim_env.BS_pos: Base station position (3x1)
%                   sim_param: Channel parameters
%
%   OUTPUT:
%   -> h_k_out - Random channel fading coefficients (Kx1 vector)
%   -> H_k_out - Random channel gain including path loss (Kx1 vector)
%
%   NOTE: This function generates completely new channel realizations,
%   unlike get_channel_mc() which retrieves pre-generated values.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_param = sim_struct.sim_param;

    % Generate new random channel fading for all users
    h_k_out = calc_h_channel(sim_struct.K, sim_param);
    
    % Calculate corresponding channel gain including path loss
    H_k_out = calc_channel_gain(sim_struct, h_k_out);
end

