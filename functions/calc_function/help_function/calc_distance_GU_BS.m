function distance_out = calc_distance_GU_BS(sim_struct)
%CALC_DISTANCE_GU_BS Calculate Euclidean distance from ground users to base station
%   This function computes the 3D Euclidean distance between each ground user
%   and the base station. The distance is used in path loss calculations for
%   channel gain determination.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing:
%                   sim_env.GU_pos: Ground user positions (3xK matrix)
%                   sim_env.BS_pos: Base station position (3x1 vector)
%
%   OUTPUT:
%   -> distance_out - Distance from each user to BS (1xK vector) in meters
%
%   FORMULA:
%   d_k = ||GU_pos_k - BS_pos||_2
%   where ||·||_2 is the Euclidean norm
%
%   NOTE: This function uses the norms() function to efficiently compute
%   distances for all users simultaneously.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Calculate Euclidean distance from each ground user to the base station
    % GU_pos is 3xK, BS_pos is 3x1, result is 1xK
    distance_out = norms(sim_struct.sim_env.GU_pos - sim_struct.sim_env.BS_pos, 2).';
end

