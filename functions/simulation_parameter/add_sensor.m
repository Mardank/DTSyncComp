function sim_struct_out = add_sensor(sim_struct)
%ADD_SENSOR Add a new sensor to the simulation structure
%   This function adds a new ground user sensor to the existing simulation
%   structure. It uses get_struct_new_K internally to ensure proper parameter
%   regeneration and consistency.
%
%   INPUT:
%   -> sim_struct - Current simulation structure containing:
%                   K: Current number of users
%                   sim_param: Simulation parameters
%                   sim_setting: Simulation settings
%                   sim_env: Environment structure
%                   channel_h_k: Current channel fading coefficients
%
%   OUTPUT:
%   -> sim_struct_out - Updated simulation structure with:
%                       K: Updated number of users (K+1)
%                       sim_env: Updated environment structure for K+1 sensors
%                       channel_h_k: Updated channel matrix (K+1 x MC_max_bound+1)
%                       GU_pos_MC: Updated position matrix (MC_max_bound+1 x K+1 x 2)
%
%   NOTE: This function is a thin wrapper over get_struct_new_K for backward
%   compatibility. Prefer get_struct_new_K(sim_struct, sim_struct.K + 1) for
%   future use. It maintains simulation parameters and settings while creating
%   a fresh environment for K+1 sensors.
%
%   NOTE: This function is used for dynamic sensor addition during
%   simulations or for extending existing simulation scenarios.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Use get_struct_new_K to add one sensor (K -> K+1)
    K_new = sim_struct.K + 1;
    sim_struct_out = get_struct_new_K(sim_struct, K_new);
    
    % Update status string to reflect the addition
    sim_struct_out.status_string = sprintf('Added sensor: K=%d -> K=%d', sim_struct.K, K_new);
    
end

