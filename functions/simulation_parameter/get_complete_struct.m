function sim_complete_out = get_complete_struct(K)
%GET_SIM_STRUCT Summary of this function goes here
%   Detailed explanation goes here
    
    sim_param = get_param_struct();
    sim_env = get_env_struct(K, sim_param);
    sim_setting = get_setting_struct();
    
    channel_h_k = gen_h_channels(K, sim_param, sim_setting.MC_max+1);

    if sim_setting.get_random
        sim_env.Data_k = sim_env.Data_k .* (0.5 + rand(K, 1));
        sim_env.complexity_k = sim_env.complexity_k .* (0.5 + rand(K, 1));
        sim_env.compression_freq_k = sim_env.compression_freq_k .* (0.5 + rand(K, 1));
        sim_env.P_kmax = sim_env.P_kmax .* (0.5 + rand(K, 1));
    % else
        % sim_env.Data_k = load('sim_env_save').sim_struct.sim_env.Data_k;
        % sim_env.complexity_k = load('sim_env_save').sim_struct.sim_env.complexity_k;
        % sim_env.compression_freq_k = load('sim_env_save').sim_struct.sim_env.compression_freq_k;
        % sim_env.P_kmax = load('sim_env_save').sim_struct.sim_env.P_kmax;
    end
    
    sim_complete_out = struct( ...
        'K', K, ...
        'baseline_mode', "proposed", ...
        'channel_h_k', channel_h_k, ...
        'sim_env', sim_env, ...
        'sim_param', sim_param, ...
        'sim_setting', sim_setting);
end

