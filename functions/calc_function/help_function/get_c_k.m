function c_k_out = get_c_k(sim_struct)
%GET_C_K Calculates the constant c_k used in the definition of the
%achievable data rate
%   INPUT:
%   -> sim_struct = struct containing the simulation parameters
%
%	OUTPUT:
%   -> c_k_out = the constant c_k 

    sim_param = sim_struct.sim_param;
    sim_env = sim_struct.sim_env;

    % Calculate the constant c_k used in the definition of the rate
    c_k_out = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;
end