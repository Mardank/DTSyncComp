function [h_k_out, H_k_out] = get_random_channel(sim_struct)
%GET_RANDOM_CHANNEL Summary of this function goes here
%   Detailed explanation goes here
            sim_param = sim_struct.sim_param;

            % Generate a new channel
            h_k_out = calc_h_channel(sim_struct.K, sim_param);

            distance_k = norms(sim_struct.sim_env.GU_pos - sim_struct.sim_env.BS_pos, 2).';
            H_k_out = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k_out;
end

