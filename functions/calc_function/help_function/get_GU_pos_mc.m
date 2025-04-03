function GU_pos_out = get_GU_pos_mc(sim_struct, mc_iter)
%GET_GU_POS_MC Summary of this function goes here
%   Detailed explanation goes here
GU_pos_out = [sim_struct.GU_pos_MC(mc_iter,:,1); ...
                sim_struct.GU_pos_MC(mc_iter,:,2); ...
                zeros(1, sim_struct.K)];
end

