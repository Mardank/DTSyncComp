function sim_envoirment_out = get_env_struct(K, sim_param)
%GET_ENVOIRMENT_STRUCT Return struct with the envoirment of the simulation
%   This function constructs a struct containing different envoirment
%   parameters
% 
% INPUT: 
%	-> K = Number of ground users
%	-> sim_parameter = Struct with the constant simulation parameters
%
% OUTPUT:
%	-> sim_envoirment_out = Struct containing the different envoirment parameters
%		- 'GU_pos', Position of the ground users (GU) [m]
%		- 'BS_pos', Position of the base-station (BS) [m]
%		- 'P_kmax', Maximum power for each ground user [dB]
%		- 'beta_k', Number of data blocks transmitted per ground user
%		- 'R_backhaul', Maximum rate for the backhaul channel
%		- 'complexity_k', Complexity of for progressing at the DT server [cycle/bit]
%		- 'h_k', Access channel fading coefficients
%       - 'current_info_str', String for info about the current sim step

% Maximum transmit power (equal distribution as default)
P_kmax = sim_param.P_kmax_equal * linspace(1+sim_param.div_scenario, 1-sim_param.div_scenario, K).'; % Maximum power for each ground user [dB]

% Position of the sensors (GU)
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


% Struct with the previously defined envoirment
sim_envoirment_out = struct( ...
    'GU_pos', GU_pos, ... % Position of the ground users (GU) [m]
	'BS_pos', BS_pos, ...
    'P_kmax', P_kmax, ... % Maximum power for each ground user [dB]
    'complexity_k', complexity_k, ... % Complexity of for progressing at the DT server
    'compression_freq_k', compression_freq_k, ... % Standard deviation of the channel
    'compression_ratio_max_k', compression_ratio_max_k, ...
    'num_source_symbols_k', num_source_symbols_k, ...
    'std_source_k', std_source_k, ...
	'Data_k', Data_k, ... % Amount of data that is transmitted
	'h_k', h_k, ... % Channel fading coefficients
	'H_k', H_k ...
    );

end

