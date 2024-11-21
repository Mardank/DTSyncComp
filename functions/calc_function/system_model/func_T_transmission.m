function T_transmission_out = func_T_transmission(compression_ratio, bandwidth_k, sim_struct)
%FUNC_T_TRANSMISSION Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    sim_env = sim_struct.sim_env;

    c_k = get_c_k(sim_struct);
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

    T_transmission_out = sim_env.Data_k ./ (rate_k .* compression_ratio);
end

