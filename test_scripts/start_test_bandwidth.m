clear
% close all 

rng(5,"twister") 

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_param.B = 150;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

c_k = get_c_k(sim_struct);

sim_struct.baseline_mode = "ps";
res_out = stackelberg_algorithm(sim_struct);

abs(sim_struct.channel_h_k(:,1)).'

bandwidth_k = res_out.result_leader_last.bandwidth_k;
compression_ratio_k = ones(K, 1) .* res_out.result_leader_last.compression_ratio_k;
processing_freq_server_k = res_out.result_leader_last.processing_freq_server_k;

T_compression_k_v1 = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k_v1 = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k_v1 = func_T_processing(processing_freq_server_k, sim_struct);

T_compression_k_v1 + T_transmission_k_v1 + T_processing_k_v1

%% Plot the communication rate over the bandwidth
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

range_bandwidth = logspace(log10(0.01), log10(sim_struct.sim_param.B), 100);
rate_k = range_bandwidth .* log2(1 + c_k./range_bandwidth);

figure(5)
hold off
plot(range_bandwidth, rate_k);
hold on
grid on
plot(bandwidth_k, bandwidth_k .* log2(1 + c_k./bandwidth_k), 'ro')
xlabel("bandwidth $b_k$ [Hz]")
ylabel("rate $r_k$")
legend("k=1", "k=2", "k=3", "k=4", "CVX")
title("Data rate over the bandwidth")

%% Plot the communication rate
figure(2)
hold off
range_bandwidth = logspace(-2, log10(sim_struct.sim_param.B), 100);
rate_k = range_bandwidth .* log2(1 + c_k./range_bandwidth);

T_trans_over_bandwidth = zeros(K, 100);
for k = 1:K
    T_trans_over_bandwidth(k, :) = sim_struct.sim_env.Data_k(k) ./ (rate_k(k, :) .* compression_ratio_k(k));
end

loglog(range_bandwidth, T_compression_k_v1 + T_processing_k_v1 + T_trans_over_bandwidth)
hold on
grid on
plot(bandwidth_k, T_transmission_k_v1 + T_compression_k_v1 + T_processing_k_v1, 'ro-')
xlabel("bandwidth $b_k$ [Hz]")
ylabel("$T_k^\mathrm{comp} + T_k^\mathrm{tr} + T_k^\mathrm{DT}$")
legend("k=1", "k=2", "k=3", "k=4", "CVX")
title("Completion time over the bandwidth")

%% Plot the bar plot of the completion time
figure(3)
text_barplot = {'k=1', 'k=2', 'k=3', 'k=4'};
X = categorical(text_barplot);
Y_time = [T_compression_k_v1, T_transmission_k_v1, T_processing_k_v1];
bar(X, Y_time, "stacked")
legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$')
title("Stackelberg Algorithm solution")
ylabel("Completion time $(T_k^\mathrm{comp}, T_k^\mathrm{tr}, T_k^\mathrm{DT})$")

%% Calculate and plot the centralized solution
res_out_centralized = centralized_problem_minmax(sim_struct);

figure(4)
Y_time_cent = [res_out_centralized.T_compression_k, ...
    res_out_centralized.T_transmission_k, res_out_centralized.T_processing_k];
bar(X, Y_time_cent, "stacked")
legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$')
title("Centralized algorithm solution")
ylabel("Completion time $(T_k^\mathrm{comp}, T_k^\mathrm{tr}, T_k^\mathrm{DT})$")
