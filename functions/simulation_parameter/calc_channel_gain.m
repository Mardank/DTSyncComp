function H_k_out = calc_channel_gain(sim_struct, h_k_in)
%CALC_CHANNEL_GAIN Calculate channel gain including path loss and fading
%   This function computes the complete channel gain for each user by
%   combining the path loss model with small-scale fading coefficients.
%   The channel gain determines the signal strength at the receiver.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing:
%                   sim_env.GU_pos: Ground user positions (3xK)
%                   sim_env.BS_pos: Base station position (3x1)
%                   sim_param: Channel parameters
%   -> h_k_in - Small-scale fading coefficients (Kx1 vector)
%
%   OUTPUT:
%   -> H_k_out - Complete channel gain (Kx1 vector)
%
%   FORMULA:
%   H_k = sqrt(A_0) * d_k^(-α/2) * h_k
%   where:
%   - A_0 is the reference channel power
%   - d_k is the distance from user k to base station
%   - α is the path loss exponent
%   - h_k is the small-scale fading coefficient
%
%   NOTE: This represents the complete channel gain including both
%   large-scale path loss and small-scale fading effects.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    sim_param = sim_struct.sim_param;

    % Calculate distances from each user to base station
    distance_k = calc_distance_GU_BS(sim_struct);
    
    % Calculate complete channel gain: path loss + fading
    H_k_out = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k_in;
end

