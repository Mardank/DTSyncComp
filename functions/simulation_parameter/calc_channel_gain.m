function H_k_out = calc_channel_gain(sim_struct, h_k_in)
%CALC_CHANNEL_GAIN Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
    sim_param = sim_struct.sim_param;

    distance_k = calc_distance_GU_BS(sim_struct);
    H_k_out = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k_in;
end

