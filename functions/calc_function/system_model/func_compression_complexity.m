function eta_out = func_compression_complexity(compression_ratio, sim_struct)
%FUNC_COMPRESSION_COMPLEXITY Calculate compression algorithm complexity
%   This function computes the computational complexity of the compression
%   algorithm as a function of the compression ratio. The complexity grows
%   exponentially with the compression ratio, reflecting the increased
%   computational effort required for higher compression.
%
%   INPUT:
%   -> compression_ratio - Compression ratio for each user (Kx1 vector)
%   -> sim_struct - Simulation structure containing:
%                   sim_param.compression_alg_const: Algorithm complexity constant
%
%   OUTPUT:
%   -> eta_out - Compression complexity for each user (Kx1 vector)
%
%   FORMULA:
%   η_k = exp(β_k * C) - exp(C)
%   where:
%   - β_k is the compression ratio for user k
%   - C is the compression algorithm constant
%
%   NOTE: This represents the computational complexity scaling factor.
%   Higher compression ratios require exponentially more computation.
%
%   NOTE: This documentation was enhanced using AI assistance.
        
    sim_param = sim_struct.sim_param;

    % Calculate compression complexity using exponential scaling
    % η = exp(β * C) - exp(C)
    eta_out = exp(compression_ratio .* sim_param.compression_alg_const) - exp(sim_param.compression_alg_const);
end
