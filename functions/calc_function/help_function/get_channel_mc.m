function [h_k_out, H_k_out] = get_channel_mc(sim_struct, mc_current)
%GET_HK_MATRIX Summary of this function goes here
%   Detailed explanation goes here
    
    sim_param = sim_struct.sim_param;

    % Update the channel
    h_k_out = sim_struct.channel_h_k(1:sim_struct.K, mc_current);

    distance_k = calc_distance_GU_BS(sim_struct);
    H_k_out = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k_out;
end

