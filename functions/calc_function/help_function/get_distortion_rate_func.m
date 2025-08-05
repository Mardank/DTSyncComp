function distortion_k_out = get_distortion_rate_func(compratio_k, sim_struct)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

sim_env = sim_struct.sim_env;
distortion_k_out = ones(sim_struct.K, 1);

for i = 1:sim_struct.K
    data_symbol_size_k = ceil(calc_entropy_gaussian(sim_env.std_source_k(i)));
    distortion_k_out(i) = sim_env.std_source_k(i)^2 * (1 - 2^(2*data_symbol_size_k * (1/compratio_k(i) - 1)));
end

end

