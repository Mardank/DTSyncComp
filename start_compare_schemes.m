
% close all
clear

% rng(7,"twister")

K = 4;
sim_struct = get_complete_struct(K);

sim_struct.sim_param.B = sim_struct.sim_param.B/1e3;

sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 1;
% sim_struct.channel_h_k = load('test_channel.mat').sim_struct.channel_h_k;
% sim_struct.channel_h_k = ones(K, 1) * mean(sim_struct.channel_h_k)
% sim_struct.channel_h_k(:,1) = linspace(1 - 1e-2, 1 + 1e-3, 4).';

abs(sim_struct.channel_h_k(:,1)).'

variation_max = 2;
min_power = 18;
max_power = 20;
range_power_dBm = linspace(min_power, max_power, variation_max);
range_power = db2pow(range_power_dBm) * 1e-3;

default_P_kmax = sim_struct.sim_env.P_kmax;

list_schemes = ["ps", "bs1", "bs2", "bs3", "bs4", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 3, 5];

num_scenarios = length(calc_schemes);
Y_beta = zeros(num_scenarios, K);
Y_bandwidth = zeros(num_scenarios, K);
Y_proc = zeros(num_scenarios, K);

Y_time = zeros(1, K);
T_comp = zeros(num_scenarios, K);
T_trans = zeros(num_scenarios, K);
T_proc = zeros(num_scenarios, K);
T_stacked = zeros(K*num_scenarios, 3);

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', 'same ratio $(\beta = \beta_k)$', 'fixed $f_k^\mathrm{DT} and $b_k$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

%% iterate over the parameter
var_iter = 1;
fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)

% Set the transmit power
sim_struct.sim_env.P_kmax = range_power(var_iter) * ones(K, 1);

% Vary over the baseline schemes
for var_iter = 1:length(calc_schemes)
    sim_struct.baseline_mode = list_schemes(calc_schemes(var_iter));

    res_out = mc_evaluation(sim_struct);

    mean_comp_ratio_default = mean(res_out.compression_ratio_stackelberg, 1);
    Y_beta(var_iter, :) = mean_comp_ratio_default;
    Y_time(var_iter) = mean(res_out.T_total_stackelberg);
    Y_bandwidth (var_iter, :) = mean(res_out.bandwidth_stackelberg, 1);
    Y_proc (var_iter, :) = mean(res_out.processing_stackelberg, 1);

    T_comp(var_iter, :) = mean(res_out.T_comp_stackelberg, 1);
    T_trans(var_iter, :) = mean(res_out.T_trans_stackelberg, 1);
    T_proc(var_iter, :) = mean(res_out.T_proc_stackelberg, 1);
end

for var_iter = 1:num_scenarios
    T_stacked((var_iter-1)*K+1:var_iter*K, :) ...
        = [T_comp(var_iter, :); T_trans(var_iter, :); T_proc(var_iter, :)].';
end

for schemes_iter = 1:length(calc_schemes)
    added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end


%% Generate Plots
base_path = fullfile("results", "scenario_test");
gen_output_folder(base_path)

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();
set(groot, 'DefaultAxesFontSize', 12)

text_barplot = {'Scenario: default','Scenario: fixed $f^\mathrm{DT}_k$', 'Scenario: fixed $b_k$', 'Scenario: fixed $b_k$ and $f^\mathrm{DT}_k$'};
X = categorical(text_barplot);
X = reordercats(X, text_barplot);

%
fig_beta_plot = figure(1);

subplot(2,2,1)
b_beta = bar(X,Y_beta);

for i = 1:K
    b_beta(i).Interpreter = "latex";
    b_beta(i).Labels = repmat(sprintf('$k=%d$', i), num_scenarios, 1);
end

grid on
ylim([0.9, ceil(max(Y_beta(:)) * 10)/10 + 0.1])
lgd = legend('$\beta_1$', '$\beta_2$', '$\beta_3$', '$\beta_4$');
colororder('reef')
set(lgd, 'FontSize', 12);

ylabel('Compression ratio $\beta_k$')
title('$\textbf{DT processing speed $\mathbf{\beta_k}$ in different scenarios}$')

%
% figure_individual_plot = figure(2);

subplot(2,2,2)
newY = reshape([reshape(T_stacked,4,[]); zeros(1,numel(T_stacked)/4)],[],3);
b_time = bar(newY,'stacked');

num_scenarios = length(text_barplot);
xlim([0 num_scenarios*(K+1)])
set(gca,'XTick',(K+1)/2:(K+1):num_scenarios*(K+1))
set(gca,'XTickLabel', text_barplot)
grid on

legend_test = strings(1, K);
for i = 1:K
    legend_test(i) = sprintf('$k=%d$', i);
end
legend_final = strings(1, num_scenarios*(K+1));
for i = 1:num_scenarios
    start_idx = (i-1)*K + i;
    end_idx = start_idx + K-1;

    legend_final(start_idx:end_idx) = legend_test;
    legend_final(i*(K+1)) = "";
end

b_time(3).Interpreter = "latex";
b_time(3).Labels = legend_final;
b_time(3).LabelLocation = "end-outside";

ylabel('completion time [s]')
lgd = legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$');
set(lgd, 'FontSize',12);
lgd.Location = "northwest";
% lgd.Position(4) = 0.16;
title('$\textbf{Time required in different scenarios}$')

%
% fig_comp_plot = figure(3);

subplot(2,2,3)
b_bandwidth = bar(X,Y_bandwidth);

for i = 1:K
    b_bandwidth(i).Interpreter = "latex";
    b_bandwidth(i).Labels = repmat(sprintf("$k=%d$", i), num_scenarios, 1);
end

grid on
lgd = legend('$b_1$', '$b_2$', '$b_3$', '$b_4$');
colororder('reef')
set(lgd, 'FontSize', 12);

ylabel('Bandwidth $b_k$')
title('$\textbf{Bandwidth $\mathbf{b_k}$ in different scenarios}$')

%
% fig_proc_plot = figure(4);

subplot(2,2,4)
b_proc = bar(X,Y_proc);

grid on
lgd = legend('$f^\mathrm{DT}_1$', '$f^\mathrm{DT}_2$', '$f^\mathrm{DT}_3$', '$f^\mathrm{DT}_4$');
colororder('reef')
set(lgd, 'FontSize', 12);

for i = 1:K
    b_proc(i).Interpreter = "latex";
    b_proc(i).Labels = repmat(sprintf("$k=%d$", i), num_scenarios, 1);
end

ylabel('DT processing speed $f^\mathrm{DT}_k$ [Hz]')
title('$\textbf{DT processing speed $\mathbf{f^\mathrm{DT}_k}$ in different scenarios}$')
