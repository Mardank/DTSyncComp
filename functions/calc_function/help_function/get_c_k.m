function c_k_out = get_c_k(sim_struct)
%GET_H_ACCESS_CHANNEL Fading of the channels

    sim_param = sim_struct.sim_param;
    sim_env = sim_struct.sim_env;

    c_k_out = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;
end