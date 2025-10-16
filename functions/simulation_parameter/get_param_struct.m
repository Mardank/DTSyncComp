function sim_param_out = get_param_struct()
%GET_PARAM_STRUCT Return struct with the constant parameters used in the simulation
%   This function constructs a struct containing different constant 
%	parameters and returns it to the user
%	- does not depend on any external parameters
%
% OUTPUT:
%	-> sim_envoirment_out - Struct containing the different constant parameters
%    	- 'A_0', Channel power at reference distance 1m [dB]
%    	- 'N_0', square root of the power spectral density of the channel noise
%    	- 'kappa_m', Energy ratio between the NLOS and LOS components
%    	- 'B', Total bandwidth for all channels [Hz]
%    	- 'cpu_frequency', The computing frequency of the DT server [Hz]
%    	- 'uav_frequency', The computing frequency of the UAV server [Hz]
%    	- 'E_access_min', Minimum energy level access channel [dB]
%    	- 'E_fronthaul_min', Minimum energy level fronthaul channel [dB]
%    	- 'P_kmax_equal', Maximum power for each user [dB]
%    	- 'P_umax', Maximum power for the UAV [dB]
%    	- 'delta_T', Maximum delay for the backhaul channel
%		- 'compression_rate', Compression rate
%		- 'compression_alg_const', Constant related to the compression alg
%    	- 'std_fading', Standard deviation of the access channel 
%    	- 'std_fronthaul_sigma', Standard deviation of the fronthaul channel
%    	- 'factor_backhaul', Factor for calculating the max rate in backhaul channel
%    	- 'X', Amount of data in one data block [bit]
%    	- 'compression_percentage', Percentage of sensors that perform data compression [0-1]

sim_param_out = struct( ...
    'A_0', {db2pow(-30)}, ... % Reference channel power at 1 m (linear power)
    'N_0', {db2pow(-90) * 1e-3}, ... % Noise power spectral density (linear units)
    'kappa_m', {1e1}, ... % Rician K-factor (LOS/NLOS power ratio)
    'pathloss_exp', {2}, ... % Path-loss exponent (LOS scenario)
    'B', {2 * 1e03}, ... % Total system bandwidth [Hz]
    'C_DT', {125 * 1e06}, ... % DT server computing frequency [cycles/s]
    'P_kmax_equal', {db2pow(16) * 1e-3}, ... % Max transmit power per user [W]
    'beta_max', {50}, ... % Upper bound on compression ratio β
    'compression_alg_const', {0.25}, ... % Compression algorithm complexity constant
    'length_flying_square', {1.0 * 1e3}, ... % Side length of simulation area [m]
    'height_bs', {50}, ... % Base-station height [m]
    'min_distance', {200}, ... % Min GU-to-BS horizontal distance [m]
    'std_fading', {1}, ... % Std. dev. of small-scale fading
    'dim_lambda_k', {2}, ... % Dimension of dual variable vector per user
    'lambda_init_const', {0.5}, ... % Initial value for λ components
    'compression_freq_k_equal', {200 * 1e3}, ... % Sensor compression frequency [Hz]
    'complexity_k_equal', {1.25 * 1e3}, ... % Server processing complexity [cycles/bit]
    'std_source_k_equal', {1.5}, ... % Std. dev. of Gaussian source per user
    'num_source_symbols_k_equal', {800}, ... % Number of source symbols per user
    'div_scenario', {0.6}, ... % Heterogeneity factor across users (0=uniform, 1=highly diverse)
    'scaling_time_distortion', {2}, ... % Weight for time–distortion trade-off in objective
    'compression_percentage', {0.7} ... % Percentage of sensors that perform data compression [0-1]
    );

end

