function rate_k_out = get_rate_compressionratio(compression_ratio_k, sim_struct)
%GET_RATE_COMPRESSIONRATIO Summary of this function goes here
%   Detailed explanation goes here

sim_env = sim_struct.sim_env;
rate_k_out = ones(sim_struct.K, 1);

for i = 1:sim_struct.K
    rate_k_out(i) = sim_env.Data_k(i)/(sim_env.num_source_symbols_k(i) * compression_ratio_k(i));
end

end

