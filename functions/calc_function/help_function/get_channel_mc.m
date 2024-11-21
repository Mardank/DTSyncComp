function [h_k_out, H_k_out] = get_channel_mc(sim_struct, mc_current)
%GET_CHANNEL_MC Returns the channel fading and channel gain used in
%Monte-Carlo iteration mc_current
%   INPUT:
%   -> sim_struct = struct containing the simulation parameters
%   -> mc_current = the current Monte-Carlo iteration
%
%	OUTPUT:
%   -> h_k_out = channel fading in MC iteration mc_current
%   -> H_k_out = channel gain in MC iteration mc_current
    
    sim_param = sim_struct.sim_param;

    % Get the channel fading for the current Monte-Carlo iteration
    h_k_out = sim_struct.channel_h_k(1:sim_struct.K, mc_current);

    % Caculate the distance between the sensors and the base-station
    distance_k = calc_distance_GU_BS(sim_struct);

    % Calculate the channel gain based of the distance and the fading
    H_k_out = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k_out;
end

