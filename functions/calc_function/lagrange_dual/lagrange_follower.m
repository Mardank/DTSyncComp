function lagrange_out = lagrange_follower(compression_ratio, mu_transmission, rate, lambda, k, sim_struct)
%LAGRANGE_FOLLOWER Calculates the Lagrange function of the follower for
%given compression ratio, auxiliary variable mu, achievable data rate and
%dual variables by using the sub gradient
%   INPUT:
%   -> compression_ratio = the compression ratio of the follower
%   -> mu_transmission = the auxiliary value mu of the follower
%   -> rate = the current communication rate of the follower
%   -> lambda = the dual variable of the follower (1x2)
%   -> K = the number of sensors
%   -> sim_struct = struct containing the simulation parameters 
%
%	OUTPUT:
%   -> lagrange_out = the value of the Lagrange function

    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;
    
    % Calculate the objective of the follower
    f_time = sim_env.Data_k(k) / sim_env.compression_freq_k(k) * exp(compression_ratio .* sim_param.compression_alg_const) ...
        + sim_env.Data_k(k)/rate .* mu_transmission;

    % Get the sub-gradient the follower
    g_subgradient = subgradient_follower(compression_ratio, mu_transmission);
    
    % Calculate the value of the Lagrange function
    lagrange_out = f_time + lambda.' * g_subgradient; 
end

