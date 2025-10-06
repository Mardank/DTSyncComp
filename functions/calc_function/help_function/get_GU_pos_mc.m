function GU_pos_out = get_GU_pos_mc(sim_struct, mc_iter)
%GET_GU_POS_MC Extract ground user positions for a specific Monte Carlo iteration
%   This function retrieves the 3D coordinates of all ground users (GUs) for
%   a given Monte Carlo iteration. The positions are stored in a 3xK matrix
%   where each column represents one user's (x, y, z) coordinates.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing pre-generated positions
%   -> mc_iter - Monte Carlo iteration index (scalar)
%
%   OUTPUT:
%   -> GU_pos_out - Ground user positions (3xK matrix)
%                   Row 1: x-coordinates
%                   Row 2: y-coordinates  
%                   Row 3: z-coordinates (assumed to be 0 for ground users)
%
%   NOTE: The z-coordinate is set to 0 since these are ground users.
%   The positions are pre-generated and stored in sim_struct.GU_pos_MC
%   with dimensions (MC_max_bound+1 x K x 2) for x and y coordinates.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Extract x and y coordinates for the specified Monte Carlo iteration
% and set z-coordinates to 0 for ground users
GU_pos_out = [sim_struct.GU_pos_MC(mc_iter,:,1); ...  % x-coordinates
                sim_struct.GU_pos_MC(mc_iter,:,2); ...  % y-coordinates
                zeros(1, sim_struct.K)];                % z-coordinates (ground level)
end

