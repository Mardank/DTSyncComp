function sim_complete_out = get_complete_struct(K)
%GET_SIM_STRUCT Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
    sim_param = get_param_struct();
    sim_env = get_env_struct(K, sim_param);
    sim_setting = get_setting_struct();
    
    channel_h_k = gen_h_channels(K, sim_param, sim_setting.MC_max_bound+1);
    status_string = 'Default';

    sim_complete_out = struct( ...
        'K', K, ...
        'baseline_mode', "proposed", ...
        'channel_h_k', channel_h_k, ...
        'status_string', status_string, ...
        'sim_env', sim_env, ...
        'sim_param', sim_param, ...
        'sim_setting', sim_setting);
end

