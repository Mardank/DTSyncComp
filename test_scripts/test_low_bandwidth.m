clear

rng(5,"twister") 

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.L_max = 100;
sim_struct.sim_setting.epsilon = 1e-9;
sim_struct.sim_setting.t_step_min = 1e-8;

% sim_struct.sim_param.B = 1e2;

sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 1;
sim_struct.sim_param.B = 150;

[sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, 1);

res_out = stackelberg_algorithm(sim_struct);
bandwidth_k = res_out.result_leader_last.bandwidth_k;
compression_ratio_k = ones(K, 1) .* res_out.result_leader_last.compression_ratio_k;
processing_freq_server_k = res_out.result_leader_last.processing_freq_server_k;

T_compression_k_v1 = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k_v1 = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k_v1 = func_T_processing(processing_freq_server_k, sim_struct);

[T_compression_k_v1 + T_transmission_k_v1 + T_processing_k_v1].'

%% Monte-Carlo
mc_out = mc_evaluation(sim_struct);
[mean(mc_out.T_comp_stackelberg, 1) + mean(mc_out.T_trans_stackelberg, 1) + mean(mc_out.T_proc_stackelberg, 1)]

%% Centralized
res_out_centralized = centralized_problem_minmax(sim_struct);

[res_out_centralized.T_compression_k.'; ...
    res_out_centralized.T_transmission_k.'; ...
    res_out_centralized.T_processing_k.'; ...
    res_out_centralized.T_compression_k.' + ...
        res_out_centralized.T_transmission_k.' + ...
        res_out_centralized.T_processing_k.']

figure(1)
plot(1:length(res_out.bandwidth_k_over_l(:))/4, res_out.bandwidth_k_over_l)
