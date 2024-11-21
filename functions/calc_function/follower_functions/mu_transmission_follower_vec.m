function mu_out = mu_transmission_follower_vec(lambda_k, rate_k, sim_struct)
%MU_TRANSMISSION_FOLLOWER Calculates the optimal value of the auxiliary
% variable mu for all followers
%   INPUT:
%   -> lambda = dual variable of size (Kx2)
%   -> rate = the rate of the k-th follower (Kx1)
%   -> sim_struct = struct containing the simulation parameters
%   
%	OUTPUT:
%   -> mu_out = optimal mu of all followers

    sim_env = sim_struct.sim_env;
    
    % Calculate the value of the mu for all followers
    mu_out = sqrt(lambda_k(:, 2) .* rate_k./sim_env.Data_k);
end

