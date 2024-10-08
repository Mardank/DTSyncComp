function eta_out = func_compression_complexity(compression_ratio, sim_param)
%FUNC_COMPRESSION_COMPLEXITY Summary of this function goes here
%   Detailed explanation goes here
    
    eta_out = exp(compression_ratio .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const);
end

