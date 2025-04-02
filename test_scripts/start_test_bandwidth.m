clear
% close all 

% rng(5,"twister") 

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_param.B = 150;

sim_struct.sim_param.beta_max = 3;
sim_struct.sim_env.compression_ratio_max_k = sim_struct.sim_param.beta_max * ones(K, 1);
sim_struct.sim_param.compression_alg_const = 3;


sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

c_k = get_c_k(sim_struct);

sim_struct.baseline_mode = "bs2";
res_out = stackelberg_algorithm(sim_struct);

abs(sim_struct.channel_h_k(:,1)).'

bandwidth_k = res_out.result_leader_last.bandwidth_k;
compression_ratio_k = ones(K, 1) .* res_out.result_leader_last.compression_ratio_k;
processing_freq_server_k = res_out.result_leader_last.processing_freq_server_k;

T_compression_k_v1 = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k_v1 = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k_v1 = func_T_processing(processing_freq_server_k, sim_struct);

T_compression_k_v1 + T_transmission_k_v1 + T_processing_k_v1

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

bars_color = color_bars();
X_sensor = ["$k = 1$", "$k = 2$", "$k = 3$", "$k = 4$"];


figure(1)
%% Plot the communication rate over the bandwidth

range_bandwidth = logspace(log10(0.01), log10(sim_struct.sim_param.B), 100);
rate_k = range_bandwidth .* log2(1 + c_k./range_bandwidth);

subplot(2,3,1)
hold off
plot(range_bandwidth, rate_k);
hold on
grid on
plot(bandwidth_k, bandwidth_k .* log2(1 + c_k./bandwidth_k), 'ro')
xlabel("bandwidth $b_k$ [Hz]")
ylabel("rate $r_k$")
legend("k=1", "k=2", "k=3", "k=4", "CVX", Location="best")
title("Data rate over the bandwidth")

%% Plot the communication rate
subplot(2,3,2)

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
legend("k=1", "k=2", "k=3", "k=4", "CVX", Location="best")
title("Completion time over the bandwidth")

%% Plot the bar plot of the completion time
subplot(2,3,3)

text_barplot = {'k=1', 'k=2', 'k=3', 'k=4'};
X = categorical(text_barplot);
Y_time = [T_compression_k_v1, T_transmission_k_v1, T_processing_k_v1];
bar(X, Y_time, "stacked")
grid on
legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$', Location="east")
title("Stackelberg Algorithm solution")
ylabel("Completion time $(T_k^\mathrm{comp}, T_k^\mathrm{tr}, T_k^\mathrm{DT})$")

%% Calculate and plot the centralized solution
subplot(2,3,4)

b = bar(X_sensor, bandwidth_k);
ylabel("bandwidth $b_k$")
b.FaceColor = "#7E2F8E";
grid on
ylim([0 700])
title("Allocated bandwidth $b_k$ of sensor $k$")

%% Plot the compression ratio
subplot(2,3,5)

b = bar(X_sensor, compression_ratio_k);
ylabel("compression ratio $\beta_k$")
b.FaceColor = "#77AC30";
grid on
title("Compression ratio $\beta_k$ of sensor $k$")

%% Plot the DT processing speed
subplot(2,3,6)

b = bar(X_sensor, processing_freq_server_k);
ylabel("DT processing speed $f_k^\mathrm{DT}$")
b.FaceColor = "#EDB120";
grid on
title("DT processing speed $f_k^\mathrm{DT}$ of sensor $k$")

colororder("reef")
