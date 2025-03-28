function distortion_k_out = get_distortion_rate_func(rate_k, sim_struct)
%GET_DISTORTION_RATE_FUNC Summary of this function goes here
%   Detailed explanation goes here

sim_env = sim_struct.sim_env;
distortion_k_out = ones(sim_struct.K, 1);

for i = 1:sim_struct.K
    distortion_k_out(i) = sim_env.std_source_k(i)^2 * 2^(-2*rate_k(i));
end

end

