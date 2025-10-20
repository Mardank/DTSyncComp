function sim_setting_out = get_setting_struct()
%GET_SETTING_STRUCT Create simulation settings structure
%   This function creates a structure containing all configurable settings
%   for the compression-stackelberg simulation, including convergence
%   parameters, iteration limits, and output control options.
%
%   OUTPUT:
%   -> sim_setting_out - Struct containing simulation settings:
%      Optimization Parameters:
%      - 't_step_min': Minimum step size for gradient updates (1e-4)
%      - 'follower_iteration_max': Maximum follower iterations (99)
%      - 'gradient_conv_bound': Gradient convergence bound (1e-5)
%      - 'stackelberg_conv_bound': Stackelberg convergence bound (1e-6)
%      - 'epsilon': Minimum feasible value (1e-5)
%      - 'L_max': Maximum Stackelberg iterations (70)
%      
%      Monte Carlo Parameters:
%      - 'MC_max_bound': Maximum MC iterations for data generation (1000)
%      - 'MC_max': Actual MC iterations for simulation (20)
%      
%      Control Flags:
%      - 'minmax_objective': Use min-max objective (true)
%      - 'get_random': Use random channels (false)
%      - 'print_iter_result': Print iteration results (false)
%      - 'print_final_result': Print final results (true)
%      - 'plot_iter_result': Plot iteration results (true)
%      - 'plot_results': Plot final results (false)
%      - 'fixed_processing_freq_server_k': Fix processing frequency (false)
%      - 'fixed_bandwidth_k': Fix bandwidth allocation (false)
%      - 'allow_partial_compression': Allow sensors to not perform compression (true)
%
%   NOTE: This function provides default settings that can be modified
%   to customize the simulation behavior.
%
%   NOTE: This documentation was enhanced using AI assistance.

sim_setting_out = struct( ...
    't_step_min', {1e-4}, ... % Initial scalar step for line search
    'follower_iteration_max', {99}, ... % Max inner iterations for follower updates
    'gradient_conv_bound', {1e-5}, ... % Threshold on gradient norm for convergence
    'stackelberg_conv_bound', {1e-6}, ... % Threshold on outer-loop convergence
    'epsilon', {1e-5}, ... % Feasibility floor for dual/primal variables
    'minmax_objective', true, ... % Use min–max objective formulation
    'get_random', false, ... % Use random channels (debug/testing)
    'print_iter_result', false, ... % Verbose per-iteration printing
    'print_final_result', true, ... % Print final summary
    'plot_iter_result', true, ... % Plot per-iteration curves
    'plot_results', false, ... % Plot final results
    'L_max', {70}, ... % Max outer (leader) iterations
    'MC_max_bound', 1000, ... % MC realizations pre-generated for buffers
    'MC_max', 20, ... % MC realizations actually used
    'fixed_processing_freq_server_k', false, ... % Fix server processing freq (if true)
    'fixed_bandwidth_k', false, ... % Fix bandwidth allocation (if true)
    'allow_partial_compression', false, ... % Allow sensors to not perform compression (if true)
    'save_runtimes', false ... % Save runtimes
    );

end

