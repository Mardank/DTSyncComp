function sim_envoirment_out = get_env_struct(K, sim_param)
%GET_ENV_STRUCT Create environment structure for simulation
%   This function constructs a comprehensive environment structure containing
%   all spatial, channel, and user-specific parameters needed for the
%   compression-stackelberg simulation. It sets up the physical environment
%   including user positions, channel conditions, and system parameters.
% 
% INPUT: 
%	-> K - Number of ground users (scalar)
%	-> sim_param - Struct with constant simulation parameters
%
% OUTPUT:
%	-> sim_envoirment_out - Struct containing environment parameters:
%		- 'GU_pos': Position of ground users (3xK matrix) [m]
%		- 'BS_pos': Position of base station (3x1 vector) [m]
%		- 'P_kmax': Maximum power for each user (Kx1 vector) [dB]
%		- 'complexity_k': Processing complexity for each user (Kx1 vector) [cycle/bit]
%		- 'compression_freq_k': Compression frequency for each user (Kx1 vector) [Hz]
%		- 'compression_ratio_max_k': Maximum compression ratio for each user (Kx1 vector)
%		- 'num_source_symbols_k': Number of source symbols for each user (Kx1 vector)
%		- 'std_source_k': Standard deviation of source for each user (Kx1 vector)
%		- 'Data_k': Data size for each user (Kx1 vector) [bits]
%		- 'h_k': Channel fading coefficients (Kx1 vector)
%		- 'H_k': Channel gain coefficients (Kx1 vector)
%		- 'compression_participants': Boolean vector indicating which sensors perform compression (Kx1 vector)
%
%   NOTE: This function sets up the complete physical environment
%   for the wireless communication simulation.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Maximum transmit power (equal distribution as default)
P_kmax = sim_param.P_kmax_equal * ones(1, K).'; % Maximum power for each ground user [W] (linear power)

% Position of the sensors (GU) - log-spaced x-coordinates for controlled near/far distribution
GU_pos = [logspace(log10(0.2), log10(0.8), K); ...
          0.25 * ones(1, K); ...
          zeros(1, K)] * sim_param.length_flying_square;

% GU_pos = [rand(2, K) * sim_param.length_flying_square; zeros(1, K)];
% ang_K = linspace(-pi/8, pi/8, K);
% GU_pos = [sim_param.length_flying_square/2 + sim_param.length_flying_square/2 * sin(ang_K); ...
%         sim_param.length_flying_square/2 + sim_param.length_flying_square/2 * cos(ang_K);...
%         zeros(1, K)];

% Position of the base-station (GU)
BS_pos = [sim_param.length_flying_square/2; sim_param.length_flying_square/2; sim_param.height_bs];
% BS_pos = [rand(2, 1) * sim_param.length_flying_square; 0];

% Complexity of for progressing at the DT server
complexity_k = sim_param.complexity_k_equal * linspace(1+sim_param.div_scenario, 1-sim_param.div_scenario, K).'; %

% Processing freq o the sensor
compression_freq_k = sim_param.compression_freq_k_equal * linspace(1-sim_param.div_scenario, 1+sim_param.div_scenario, K).';

std_source_k = ones(K, 1) * sim_param.std_source_k_equal;
num_source_symbols_k = ones(K, 1) * sim_param.num_source_symbols_k_equal;

% Data_k = 4 * 1e3 * ones(K, 1);
Data_k = get_data_k(K, std_source_k, num_source_symbols_k);

% Calculate fading in access channel
h_k = calc_h_channel(K, sim_param);    

distance_k = norms(GU_pos - BS_pos, 2).';
H_k = sqrt(sim_param.A_0) * distance_k.^(-sim_param.pathloss_exp/2) .* h_k;

compression_ratio_max_k = sim_param.beta_max * ones(K, 1);

% Generate random boolean vector for compression participants based on percentage
num_compression_sensors = round(sim_param.compression_percentage * K);
compression_participants = false(K, 1);
if num_compression_sensors > 0
    % Randomly select which sensors participate in compression
    participant_indices = randperm(K, num_compression_sensors);
    compression_participants(participant_indices) = true;
end

% Struct with the previously defined envoirment
sim_envoirment_out = struct( ...
    'GU_pos', GU_pos, ... % Ground-user positions [3×K m]
	'BS_pos', BS_pos, ... % Base-station position [3×1 m]
    'P_kmax', P_kmax, ... % Max transmit power per user [W] (linear power)
    'complexity_k', complexity_k, ... % Server processing complexity per user [cycles/bit]
    'compression_freq_k', compression_freq_k, ... % Sensor-side compression frequency per user [Hz]
    'compression_ratio_max_k', compression_ratio_max_k, ... % Max allowed compression ratio β per user
    'num_source_symbols_k', num_source_symbols_k, ... % Number of source symbols per user
    'std_source_k', std_source_k, ... % Std. dev. of Gaussian source per user
	'Data_k', Data_k, ... % Total data size per user [bits]
	'h_k', h_k, ... % Small-scale fading coefficients per user
	'H_k', H_k, ... % Overall channel gain per user (path loss × fading) [dimensionless]
	'compression_participants', compression_participants ... % Boolean vector indicating which sensors perform compression
    );

end

