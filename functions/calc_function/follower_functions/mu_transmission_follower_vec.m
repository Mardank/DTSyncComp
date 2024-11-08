function mu_out = mu_transmission_follower_vec(lambda_k, rate_k, sim_struct)
%MU_TRANSMISSION_FOLLOWER Summary of this function goes here
%   Detailed explanation goes here

    sim_env = sim_struct.sim_env;
    
    mu_out = sqrt(lambda_k(:, 2) .* rate_k./sim_env.Data_k);
end

