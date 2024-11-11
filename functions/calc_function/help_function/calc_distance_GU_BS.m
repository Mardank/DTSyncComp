function distance_out = calc_distance_GU_BS(sim_struct)
%CALC_DISTANCE_GU_BS Summary of this function goes here
%   Detailed explanation goes here

    distance_out = norms(sim_struct.sim_env.GU_pos - sim_struct.sim_env.BS_pos, 2).';
end

