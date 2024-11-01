
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 10;


variation_max = 10;
max_p = 0.75;
range_p = linspace(0, max_p, variation_max);

default_P_kmax = sim_struct.sim_env.P_kmax;
default_compression_freq_k = sim_struct.sim_env.compression_freq_k;
default_complexity_k = sim_struct.sim_env.complexity_k;

variation_slope = @(p) linspace(1-p, 1+p, K).';

% iterate over the different scenarios
avg_T_over_Data_k_stackelberg = zeros(variation_max, 3);
mean_Iteration_over_Data_k = zeros(variation_max, 3);

var_iter = 8;

% sim_struct.sim_env.Data_k = sim_struct.sim_env.Data_k .* [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.P_kmax = default_P_kmax .*  [0.2; 0.8; 1.2; 1.8];
% sim_struct.sim_env.complexity_k = default_complexity_k .* [0.2; 0.8; 1.2; 1.8];
sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* [0.2; 0.8; 1.2; 1.8];

% sim_struct.sim_env.P_kmax = default_P_kmax .* variation_slope(range_p(var_iter));
% sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* variation_slope(range_p(var_iter));
% sim_struct.sim_env.complexity_k = default_complexity_k .* variation_slope(range_p(var_iter));
        
%% Proposed
res_out = stackelberg_algorithm(sim_struct);
fprintf('proposed:\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);

%% Baseline scheme 1
sim_struct.baseline_mode = "bs1";
res_out_bs1 = stackelberg_algorithm(sim_struct);
fprintf('bs1:\tT_total(l = %d) = %f;\n', res_out_bs1.num_iteration, res_out_bs1.T_opt);

%% Baseline scheme 2
sim_struct.baseline_mode = "bs2";
res_out_bs2 = stackelberg_algorithm(sim_struct);
fprintf('bs2:\tT_total(l = %d) = %f;\n', res_out_bs2.num_iteration, res_out_bs2.T_opt);


