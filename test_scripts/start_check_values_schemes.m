
clear

% rng(50, 'twister')

K = 4;
div_scenario = 0.6;

sim_struct = get_complete_struct(K, div_scenario);
sim_struct.sim_setting.MC_max = 1;
sim_struct.sim_setting.t_step_min = 1e-12;
sim_struct.sim_param.lambda_init_const = 0.5;

% sim_struct.sim_param.beta_max = 3;
% sim_struct.sim_env.compression_ratio_max_k = sim_struct.sim_param.beta_max * ones(K, 1);
% sim_struct.sim_param.compression_alg_const = 3;

sim_struct.sim_param.B = 150 * 1e3;
% sim_struct_local.sim_param.B = sim_struct.sim_param.B;

mc_iter = 1;

[sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);

% sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k .* [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.P_kmax = default_P_kmax .*  [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.complexity_k = default_complexity_k .* [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* [0.2; 0.8; 1.2; 1.8];

%% Proposed
res_out = stackelberg_algorithm(sim_struct);
fprintf('proposed:\tU^l(l = %d) = %f;\n', res_out.num_iteration, res_out.utility_leader);

% %% Baseline scheme 1
% sim_struct.baseline_mode = "bs1";
% res_out_bs1 = stackelberg_algorithm(sim_struct);
% fprintf('bs1:\tU^l(l = %d) = %f;\n', res_out_bs1.num_iteration, res_out_bs1.utility_leader);
% 
% %% Baseline scheme 2
% sim_struct.baseline_mode = "bs2";
% res_out_bs2 = stackelberg_algorithm(sim_struct);
% fprintf('bs2:\tU^l(l = %d) = %f;\n', res_out_bs2.num_iteration, res_out_bs2.utility_leader);
% 
% %% Baseline scheme 3
% sim_struct.baseline_mode = "bs3";
% res_out_bs3 = stackelberg_algorithm(sim_struct);
% fprintf('bs3:\tU^l(l = %d) = %f;\n', res_out_bs3.num_iteration, res_out_bs3.utility_leader);

%% Centralized solution
sim_struct.baseline_mode = "centr";
res_out_centr = stackelberg_algorithm(sim_struct);
fprintf('centr:\tU^l = %f;\n', res_out_centr.utility_leader);

%% worst case scheme
sim_struct.baseline_mode = "wc";
res_out_wc = stackelberg_algorithm(sim_struct);
fprintf('wc:\tU^l = %f;\n', res_out_wc.utility_leader);
