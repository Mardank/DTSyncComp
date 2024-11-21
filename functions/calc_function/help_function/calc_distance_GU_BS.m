function distance_out = calc_distance_GU_BS(sim_struct)
%CALC_DISTANCE_GU_BS Function to calculate the distance from the sensors to
%the base-station (BS)
%   INPUT:
%   -> sim_struct = struct containing the simulation parameters
%
%	OUTPUT:
%   -> distance_out = the distance between the sensors and the BS

    % Calculate the distance
    distance_out = norms(sim_struct.sim_env.GU_pos - sim_struct.sim_env.BS_pos, 2).';
end

