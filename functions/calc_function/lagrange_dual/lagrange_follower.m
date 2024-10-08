function lagrange_out = lagrange_follower(compression_ratio, mu_transmission, rate, lambda, k, sim_env, sim_param)
%LAGRANGE_FOLLOWER Summary of this function goes here
%   Detailed explanation goes here

    f_time = sim_env.Data_k(k) / sim_env.compression_freq_k(k) * exp(compression_ratio .* sim_param.compression_alg_const) ...
        + sim_env.Data_k(k)/rate .* mu_transmission;
    g_subgradient = subgradient_follower(compression_ratio, mu_transmission);

    lagrange_out = f_time + lambda.' * g_subgradient; 
end

