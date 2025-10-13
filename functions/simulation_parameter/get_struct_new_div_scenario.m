function sim_struct_out = get_struct_new_div_scenario(sim_struct, div_scenario_new)
%GET_STRUCT_NEW_DIV_SCENARIO Update simulation structure for new div_scenario
%   This function takes an existing simulation structure and adapts it to a
%   new diversity scenario parameter div_scenario_new. It preserves K and all
%   simulation settings, updates sim_param.div_scenario, and regenerates all
%   environment and pre-generated data that depend on div_scenario.
%
%   INPUT:
%   -> sim_struct - Current simulation structure containing fields:
%                   K, sim_param, sim_setting, sim_env, channel_h_k, GU_pos_MC
%   -> div_scenario_new - Desired diversity scenario parameter (scalar, expected in [0, 1])
%
%   OUTPUT:
%   -> sim_struct_out - Updated structure with:
%                       sim_param.div_scenario set to div_scenario_new
%                       sim_env.complexity_k updated for new div_scenario
%                       sim_env.compression_freq_k updated for new div_scenario
%                       All other sim_env parameters preserved (unchanged)
%                       GU_pos_MC preserved (unchanged)
%                       channel_h_k preserved (unchanged)
%
%   NOTE: This function efficiently updates only div_scenario-dependent parameters.
%   Changing div_scenario affects only linspace distributions (complexity_k, compression_freq_k).
%   All channel and position data remain unchanged for consistency across diversity scenarios.

	% Validate input
	if ~isnumeric(div_scenario_new) || ~isscalar(div_scenario_new)
		error('div_scenario_new must be a numeric scalar');
	end
	
	% Copy the input structure to preserve all fields
	sim_struct_out = sim_struct;
	
	% Update the diversity scenario parameter
	sim_struct_out.sim_param.div_scenario = div_scenario_new;
	
	% Short-hands
	K = sim_struct_out.K;
	sim_param = sim_struct_out.sim_param;
	
	% Only update parameters that are actually influenced by div_scenario
	% Preserve channel data and positions since they don't depend on div_scenario
	
	% Update only the parameters that are actually influenced by div_scenario
	sim_struct_out.sim_env.complexity_k = sim_param.complexity_k_equal * linspace(1+sim_param.div_scenario, 1-sim_param.div_scenario, K).';
	sim_struct_out.sim_env.compression_freq_k = sim_param.compression_freq_k_equal * linspace(1-sim_param.div_scenario, 1+sim_param.div_scenario, K).';
	
	% Update status string to reflect the change
	sim_struct_out.status_string = sprintf('Updated div\\_scenario to %.3f (K=%d)', div_scenario_new, K);
end
