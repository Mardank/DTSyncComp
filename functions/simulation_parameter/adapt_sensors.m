function sim_struct_out = adapt_sensors(sim_struct, K_new)
%ADAPT_SENSORS Adapt the number of sensors K in simulation structure
%   This function modifies the existing simulation structure to accommodate
%   a new number of sensors K_new. It can both add and remove sensors while
%   preserving the existing simulation parameters and settings.
%
%   INPUT:
%   -> sim_struct - Current simulation structure containing:
%                   K: Current number of users
%                   sim_param: Simulation parameters
%                   sim_setting: Simulation settings
%                   sim_env: Environment structure
%                   channel_h_k: Current channel fading coefficients (K x MC_max_bound+1)
%                   GU_pos_MC: Current user positions (MC_max_bound+1 x K x 2)
%
%   -> K_new - Desired number of sensors (scalar, positive integer)
%
%   OUTPUT:
%   -> sim_struct_out - Updated simulation structure with:
%                       K: Updated number of users (K_new)
%                       sim_env: Updated environment structure for K_new sensors
%                       channel_h_k: Updated channel matrix (K_new x MC_max_bound+1)
%                       GU_pos_MC: Updated position matrix (MC_max_bound+1 x K_new x 2)
%
%   NOTE: This function uses get_struct_new_K internally to ensure consistent
%   parameter regeneration and proper distributions. It maintains simulation
%   parameters and settings while creating a fresh environment for the new
%   number of sensors.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Use the new get_struct_new_K function for consistent implementation
    sim_struct_out = get_struct_new_K(sim_struct, K_new);
    
    K_current = sim_struct.K;
    sim_struct_out.status_string = sprintf('Adapted from K=%d to K=%d', K_current, K_new);
    
end
