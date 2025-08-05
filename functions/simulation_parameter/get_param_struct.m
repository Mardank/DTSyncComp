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

sim_param_out = struct( ...
    'A_0', {db2pow(-30)}, ... % Channel power at reference distance 1m [dB]
    'N_0', {db2pow(-90) * 1e-3}, ... % square root of the power spectral density of the channel noise
    'kappa_m', {1e1}, ... % Energy ratio between the NLOS and LOS components
    'pathloss_exp', {2}, ... % Pathloss exponent for LOS communication
	'B', {1e03}, ... % Total bandwidth for all channels [Hz]
	'C_DT', {25 * 1e06}, ... % The computing frequency of the DT server
    'P_kmax_equal', {db2pow(16) * 1e-3}, ... % Maximum power for each user [dB]
	'beta_max', {50}, ... % Maximum compression ratio
	'compression_alg_const', {0.25}, ... % Compression constant
	'length_flying_square', {1.0 * 1e3}, ... % Length of the flying square
    'height_bs', {50}, ...
    'min_distance', {200}, ...
    'std_fading', {1}, ... % Standard deviation of the channel
    'dim_lambda_k', {2}, ...
    'lambda_init_const', {0.5}, ...
    'compression_freq_k_equal', {200 * 1e3}, ...
    'complexity_k_equal', {0.75 * 1e4}, ...
    'std_source_k_equal', {1.5}, ... %16
    'num_source_symbols_k_equal', {800}, ... % 400
    'div_scenario', {0.6}, ...
    'scaling_time_distortion', {2} ... % 0.075
    );

end

