
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
% sim_struct.channel_h_k(:,1) = linspace(1 - 1e-2, 1 + 1e-3, 4).';
% [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, 1);

% variation_max = 10;
% max_p = 0.75;
% range_p = linspace(0, max_p, variation_max);
% 
% default_P_kmax = sim_struct.sim_env.P_kmax;
% default_compression_freq_k = sim_struct.sim_env.compression_freq_k;
% default_complexity_k = sim_struct.sim_env.complexity_k;
% 
% variation_slope = @(p) linspace(1-p, 1+p, K).';
% 
% % iterate over the different scenarios
% avg_T_over_Data_k_stackelberg = zeros(variation_max, 3);
% mean_Iteration_over_Data_k = zeros(variation_max, 3);
% 
% var_iter = 8;

% sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k .* [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.P_kmax = default_P_kmax .*  [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.complexity_k = default_complexity_k .* [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* [0.2; 0.8; 1.2; 1.8];

%% Proposed
res_out = stackelberg_algorithm(sim_struct);
fprintf('proposed:\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);

%% Baseline scheme 1
sim_struct.baseline_mode = "bs1";
res_out_bs1 = stackelberg_algorithm(sim_struct);
fprintf('bs1:\tT_total(l = %d) = %f;\n', res_out_bs1.num_iteration, res_out_bs1.T_opt);

%% Baseline scheme 3
% sim_struct.baseline_mode = "bs2";
% res_out_centr = stackelberg_algorithm(sim_struct);
% fprintf('centr:\tT_total = %f;\n', res_out_centr.T_opt);

%% worst case scheme
sim_struct.baseline_mode = "wc";
res_out_wc = stackelberg_algorithm(sim_struct);
fprintf('wc:\tT_total = %f;\n', res_out_wc.T_opt);

%% centralized
res_out_centralized = centralized_problem_minmax(sim_struct);
fprintf('ce:\tT_total = %f;\n', res_out_centralized.T_opt);
