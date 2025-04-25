function sim_complete_out = get_complete_struct(K, div_scenario_in)
%GET_SIM_STRUCT Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
    sim_param = get_param_struct();
    sim_param.div_scenario = div_scenario_in;

    sim_env = get_env_struct(K, sim_param);
    sim_setting = get_setting_struct();

    GU_pos_MC = gen_GU_pos_mc(sim_param, sim_env.BS_pos, K, sim_setting.MC_max_bound+1);
    channel_h_k = gen_h_channels(K, sim_param, sim_setting.MC_max_bound+1);
    status_string = 'Default';

    sim_complete_out = struct( ...
        'K', K, ...
        'baseline_mode', "proposed", ...
        'channel_h_k', channel_h_k, ... 
        'GU_pos_MC', GU_pos_MC, ...
        'status_string', status_string, ...
        'sim_env', sim_env, ...
        'sim_param', sim_param, ...
        'sim_setting', sim_setting);
end

