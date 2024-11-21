function eta_out = func_compression_complexity(compression_ratio, sim_struct)
%FUNC_COMPRESSION_COMPLEXITY Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
        
    sim_param = sim_struct.sim_param;

    eta_out = exp(compression_ratio .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const);
end
