function mu_out = mu_transmission_follower_single(lambda_k, rate, k, sim_struct)
%MU_TRANSMISSION_FOLLOWER Calculates the optimal value of the auxiliary
% variable mu for follower k
%   INPUT:
%   -> lambda = dual variable of size (1x2)
%   -> rate = the rate of the k-th follower
%   -> k = the number of the user
%   -> sim_struct = struct containing the simulation parameters
%   
%	OUTPUT:
%   -> mu_out = optimal mu of the follower k

    sim_env = sim_struct.sim_env;

    % Calculate the value of the mu for follower k
    mu_out = sqrt(lambda_k(2) .* rate./sim_env.Data_k(k));
end

