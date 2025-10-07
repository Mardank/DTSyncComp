function sim_struct_out = update_complexity_k_equal(sim_struct, new_complexity_k_equal)
%UPDATE_COMPLEXITY_K_EQUAL Update per-user complexity given a new base value
%   This helper updates sim_struct.sim_param.complexity_k_equal and
%   recomputes sim_struct.sim_env.complexity_k according to the current
%   diversity parameter sim_struct.sim_param.div_scenario, mirroring the
%   construction used in get_env_struct.
%
%   INPUTS
%   -> sim_struct: Simulation structure containing fields K, sim_param, sim_env
%   -> new_complexity_k_equal: New base complexity value (cycles/bit)
%
%   OUTPUT
%   -> sim_struct_out: Updated simulation structure with new complexity_k
%
%   The per-user complexity vector is computed as:
%   complexity_k = complexity_k_equal * linspace(1+div, 1-div, K)';
%
%   NOTE: This function was created using AI assistance.

    % Update base complexity parameter
    sim_struct.sim_param.complexity_k_equal = new_complexity_k_equal;

    % Read required values
    K = sim_struct.K;
    div = sim_struct.sim_param.div_scenario;

    % Recompute per-user complexity consistent with get_env_struct
    sim_struct.sim_env.complexity_k = new_complexity_k_equal * linspace(1+div, 1-div, K).';

    sim_struct_out = sim_struct;
end


