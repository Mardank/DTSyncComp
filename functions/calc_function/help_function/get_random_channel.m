function [h_k_out, H_k_out] = get_random_channel(sim_struct)
%GET_RANDOM_CHANNEL Generates a K random channel fadings and channels gains
%   INPUT:
%   -> sim_struct = struct containing the simulation parameters
%
%	OUTPUT:
%   -> h_k_out = channel fading of K channels
%   -> H_k_out = channel gain of K channels

    sim_param = sim_struct.sim_param;

    % Generate fading and gain of a new channel
    h_k_out = calc_h_channel(sim_struct.K, sim_param);
    H_k_out = calc_channel_gain(sim_struct, h_k_out);
end

