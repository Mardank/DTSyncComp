function T_transmission_out = func_T_transmission(compression_ratio, rate_k, sim_struct)
%FUNC_T_TRANSMISSION Summary of this function goes here
%   Detailed explanation goes here

    sim_env = sim_struct.sim_env;

    T_transmission_out = sim_env.Data_k ./ (rate_k .* compression_ratio);
end

