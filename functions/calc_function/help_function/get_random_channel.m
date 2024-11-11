function [h_k_out, H_k_out] = get_random_channel(sim_struct)
%GET_RANDOM_CHANNEL Summary of this function goes here
%   Detailed explanation goes here
    sim_param = sim_struct.sim_param;

    % Generate a new channel
    h_k_out = calc_h_channel(sim_struct.K, sim_param);
    H_k_out = calc_channel_gain(sim_struct, h_k_out);
end

