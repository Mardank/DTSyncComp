
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 5;

% === Generate the noise and phase of (N)LoS ===
[theta_k, noise_k] = get_h_k_phase_noise(sim_struct);

% set the default noise
sim_struct.channel_h_k = get_channelgain_phase_noise(theta_k, noise_k, sim_struct);
[sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, 1);

% === energy ratio (kappa) range ===

variation_max = 20;
min_kappa = 0.01;
max_kappa = 10;
range_kappa = logspace(log10(min_kappa), log10(max_kappa), variation_max);

default_kapppa = sim_struct.sim_param.kappa_m;

list_schemes = ["ps", "bs1", "bs2", "bs3", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 5];

avg_T_over_kappa_stackelberg = zeros(variation_max, num_schemes);
avg_compratio_over_kappa = zeros(variation_max, num_schemes, K);

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));

% iterate over the different scenario
bs_index = 1;
for bs_iter = calc_schemes
    sim_struct.baseline_mode = list_schemes(bs_iter);
    added_legend{bs_index} = cell2mat(legend_schemes(bs_iter));

    var_iter = 1;
    
    % Vary over the chosen parameter
    while var_iter <= variation_max
        fprintf('Variation: %d/%d;\n', var_iter, variation_max)
        
        % === Generate the channel fading and gain  === 
        sim_struct.sim_param.kappa_m = range_kappa(var_iter);
        sim_struct.channel_h_k = get_channelgain_phase_noise(theta_k, noise_k, sim_struct);
        [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, 1);
        
        res_out = mc_evaluation(sim_struct);
    
        avg_T_over_kappa_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_compratio_over_kappa(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);

        close all
        var_iter = var_iter + 1;
    end

    bs_index = bs_index + 1;
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

%% Plot the avg. completion time over the energy ratio
file_name = 'var_kappa';

base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

fig_T_over_power = figure();
semilogy(range_kappa, avg_T_over_kappa_stackelberg(:, calc_schemes), 'LineWidth', 1)
title("\textbf{The completion time over the energy ratio}", ...
        "\textbf{for different baseline schemes}")
legend(added_legend, 'Location', 'northeast')
xlabel("energy ratio $\kappa$")
ylabel("max completion time")
grid on

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

%% Plot the avg. compression ratio over the energy ratio 
file_name_compratio = 'var_kappa_compratio';

fig_compratio_over_power = figure();
plot(range_kappa, avg_compratio_over_kappa(:, calc_schemes), 'LineWidth', 1)
title("\textbf{The avg. compression ratio over the energy ratio}", ...
        "\textbf{for different baseline schemes}")
legend(added_legend, 'Location', 'northeast')
xlabel("energy ratio $\kappa$")
ylabel("compression ratio $\beta_k$")
grid on
ylim([0.9, ceil(max(avg_compratio_over_kappa(:)) * 10)/10])

saveas(gcf, fullfile(base_path, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path, file_name_compratio), 'epsc')
savefig(fullfile(base_path, file_name_compratio))

%% Save the workspace
save(fullfile(base_path, [file_name, '.mat']))