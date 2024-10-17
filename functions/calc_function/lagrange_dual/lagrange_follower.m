function lagrange_out = lagrange_follower(compression_ratio, mu_transmission, rate, lambda, k, sim_struct)
%LAGRANGE_FOLLOWER Summary of this function goes here
%   Detailed explanation goes here

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;

    f_time = sim_env.Data_k(k) / sim_env.compression_freq_k(k) * exp(compression_ratio .* sim_param.compression_alg_const) ...
        + sim_env.Data_k(k)/rate .* mu_transmission;
    g_subgradient = subgradient_follower(compression_ratio, mu_transmission);

    lagrange_out = f_time + lambda.' * g_subgradient; 
end

