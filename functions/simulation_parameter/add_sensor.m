function sim_struct_out = add_sensor(sim_struct)
%ADD_SENSOR Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    sim_param = sim_struct.sim_param;
    sim_setting = sim_struct.sim_setting;
    
    % Generate new channels for new sensor
    channel_h_add = gen_h_channels(1, sim_param, sim_setting.MC_max_bound+1);
    sim_struct.channel_h_k = [sim_struct.channel_h_k; channel_h_add];
    
    sim_struct.sim_env = get_env_struct(sim_struct.K, sim_param);

    sim_struct_out = sim_struct;
end

