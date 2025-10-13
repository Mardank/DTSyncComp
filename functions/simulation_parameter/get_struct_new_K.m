function sim_struct_out = get_struct_new_K(sim_struct, K_new)
%GET_STRUCT_NEW_K Update simulation structure for new number of sensors K
%   This function takes an existing simulation structure and adapts it to
%   accommodate a new number of sensors K_new. It regenerates all K-dependent
%   parameters while preserving simulation settings and parameters.
%
%   INPUT:
%   -> sim_struct - Current simulation structure containing:
%                   K: Current number of users
%                   sim_param: Simulation parameters
%                   sim_setting: Simulation settings
%                   sim_env: Environment structure
%                   channel_h_k: Current channel fading coefficients (K x MC_max_bound+1)
%                   GU_pos_MC: Current user positions (MC_max_bound+1 x K x 2)
%                   baseline_mode: Optimization mode
%                   status_string: Current status
%
%   -> K_new - Desired number of sensors (scalar, positive integer)
%
%   OUTPUT:
%   -> sim_struct_out - Updated simulation structure with:
%                       K: Updated number of users (K_new)
%                       sim_env: Regenerated environment structure for K_new sensors
%                       channel_h_k: Regenerated channel matrix (K_new x MC_max_bound+1)
%                       GU_pos_MC: Regenerated position matrix (MC_max_bound+1 x K_new x 2)
%                       baseline_mode: Preserved from input
%                       sim_param: Preserved from input (including user-tuned values like B, lambda_init_const, C_DT)
%                       sim_setting: Preserved from input (including plotting settings)
%                       status_string: Updated to reflect the change
%
%   EXAMPLES:
%   % Create initial structure with K=4 sensors
%   sim_struct = get_complete_struct(4, 0.0);
%
%   % Adapt to 8 sensors (adding 4 more)
%   sim_struct_8 = get_struct_new_K(sim_struct, 8);
%
%   % Adapt to 2 sensors (removing 2)
%   sim_struct_2 = get_struct_new_K(sim_struct_8, 2);
%
%   % No change (returns same structure)
%   sim_struct_same = get_struct_new_K(sim_struct_2, 2);
%
%   NOTE: This function regenerates all K-dependent parameters to ensure
%   proper parameter distributions and spatial arrangements. It maintains
%   simulation parameters and settings while creating a fresh environment
%   for the new number of sensors.
%
%   NOTE: Regenerating GU_pos_MC and channel_h_k uses the current RNG state,
%   so results will differ unless the seed is fixed before calling this function.
%
%   NOTE: This function is equivalent to adapt_sensors() but provides a
%   more intuitive interface name for updating K in simulation structures.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Validate input
    if ~isnumeric(K_new) || K_new < 1 || mod(K_new, 1) ~= 0
        error('K_new must be a positive integer');
    end
    
    K_current = sim_struct.K;
    
    % If K_new equals K_current, return unchanged structure
    if K_new == K_current
        sim_struct_out = sim_struct;
        return;
    end
    
    % Copy the input structure to preserve all fields
    sim_struct_out = sim_struct;
    
    % Update the K field
    sim_struct_out.K = K_new;
    
    % Get current parameters
    sim_param = sim_struct.sim_param;
    sim_setting = sim_struct.sim_setting;
    
    % Regenerate all K-dependent data for the new number of sensors
    % This ensures proper parameter distributions and spatial arrangements
    
    % Generate new environment structure (this regenerates all K-dependent parameters)
    sim_struct_out.sim_env = get_env_struct(K_new, sim_param);
    
    % Regenerate user positions for all K_new sensors
    sim_struct_out.GU_pos_MC = gen_GU_pos_mc(sim_param, sim_struct_out.sim_env.BS_pos, K_new, sim_setting.MC_max_bound+1);
    
    % Regenerate channel fading coefficients for all K_new sensors
    sim_struct_out.channel_h_k = gen_h_channels(K_new, sim_param, sim_setting.MC_max_bound+1);
    
    % Update status string to reflect the change
    sim_struct_out.status_string = sprintf('Updated from K=%d to K=%d', K_current, K_new);
    
end
