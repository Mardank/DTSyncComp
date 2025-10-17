function sim_complete_out = get_complete_struct(K, div_scenario_in)
%GET_COMPLETE_STRUCT Create complete simulation structure
%   This function creates a comprehensive simulation structure that combines
%   all necessary parameters, environment settings, and pre-generated data
%   for Monte Carlo simulations. It serves as the main initialization
%   function for the compression-stackelberg simulation framework.
%
%   INPUT:
%   -> K - Number of ground users (scalar)
%   -> div_scenario_in - Diversity scenario parameter (scalar)
%                        Controls the variation in user parameters
%
%   OUTPUT:
%   -> sim_complete_out - Complete simulation structure containing:
%                         K: Number of users
%                         baseline_mode: Optimization mode ("proposed")
%                         channel_h_k: Pre-generated channel fading (K x MC_max_bound+1)
%                         GU_pos_MC: Pre-generated user positions (MC_max_bound+1 x K x 2)
%                         status_string: Simulation status ("Default")
%                         sim_env: Environment parameters
%                         sim_param: System parameters
%                         sim_setting: Simulation settings
%
%   NOTE: This function initializes all components needed for running
%   the complete compression-stackelberg optimization simulation.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    % Get base simulation parameters
    sim_param = get_param_struct();
    sim_param.div_scenario = div_scenario_in;
    
    % Generate environment and settings structures
    sim_env = get_env_struct(K, sim_param);
    sim_setting = get_setting_struct();

    % Pre-generate Monte Carlo data for efficient simulation
    GU_pos_MC = gen_GU_pos_mc(sim_param, sim_env.BS_pos, K, sim_setting.MC_max_bound+1);
    channel_h_k = gen_h_channels(K, sim_param, sim_setting.MC_max_bound+1);
    status_string = 'Default';

    % Create complete simulation structure
    sim_complete_out = struct( ...
        'K', K, ... % Number of ground users
        'baseline_mode', "proposed", ... % Algorithmic mode / baseline selector
        'channel_h_k', channel_h_k, ... % Pre-generated access channel fading (K×(MC_max_bound+1))
        'GU_pos_MC', GU_pos_MC, ... % Pre-generated GU positions over MC (N_MC×K×2)
        'status_string', status_string, ... % Status marker for run bookkeeping
        'sim_env', sim_env, ... % Environment struct (positions, gains, limits)
        'sim_param', sim_param, ... % Constant system parameters
        'sim_setting', sim_setting); % Tunable simulation settings
end

