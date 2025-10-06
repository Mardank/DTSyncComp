function c_k_out = get_c_k(sim_struct)
%GET_C_K Calculate channel-dependent constant for achievable data rate
%   This function computes the constant c_k that appears in the achievable
%   data rate formula. This constant combines the transmit power, channel
%   gain, and noise power to determine the signal-to-noise ratio (SNR)
%   for each user.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing:
%                   sim_env.P_kmax: Maximum transmit power for each user (Kx1)
%                   sim_env.H_k: Channel gain for each user (Kx1)
%                   sim_param.N_0: Noise power spectral density (scalar)
%
%   OUTPUT:
%   -> c_k_out - Channel constant for each user (Kx1 vector)
%
%   FORMULA:
%   c_k = (P_kmax * |H_k|²) / N_0
%   where:
%   - P_kmax is the maximum transmit power of user k
%   - |H_k|² is the channel gain magnitude squared
%   - N_0 is the noise power spectral density
%
%   NOTE: This represents the SNR scaling factor for each user's channel.
%
%   NOTE: This documentation was enhanced using AI assistance.

    sim_param = sim_struct.sim_param;
    sim_env = sim_struct.sim_env;

    % Calculate the constant c_k used in the achievable rate formula
    % c_k = (P_kmax * |H_k|²) / N_0
    c_k_out = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;
end