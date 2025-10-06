function sim_struct_out = add_sensor(sim_struct)
%ADD_SENSOR Add a new sensor to the simulation structure
%   This function adds a new ground user sensor to the existing simulation
%   structure. It generates new channel fading coefficients for the additional
%   sensor and updates the environment structure accordingly.
%
%   INPUT:
%   -> sim_struct - Current simulation structure containing:
%                   K: Current number of users
%                   sim_param: Simulation parameters
%                   sim_setting: Simulation settings
%                   channel_h_k: Current channel fading coefficients
%
%   OUTPUT:
%   -> sim_struct_out - Updated simulation structure with:
%                       K: Updated number of users (K+1)
%                       channel_h_k: Extended channel matrix
%                       sim_env: Updated environment structure
%
%   NOTE: This function is used for dynamic sensor addition during
%   simulations or for extending existing simulation scenarios.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_param = sim_struct.sim_param;
    sim_setting = sim_struct.sim_setting;
    
    % Generate new channel fading coefficients for the additional sensor
    channel_h_add = gen_h_channels(1, sim_param, sim_setting.MC_max_bound+1);
    
    % Append new channel coefficients to existing matrix
    sim_struct.channel_h_k = [sim_struct.channel_h_k; channel_h_add];
    
    % Update environment structure to include the new sensor
    sim_struct.sim_env = get_env_struct(sim_struct.K, sim_param);

    sim_struct_out = sim_struct;
end

