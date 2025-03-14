
close all
clear

%% Simulation Setup
K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 15;
% sim_struct.channel_h_k = load('test_channel.mat').sim_struct.channel_h_k;%

% Generate the noise and phase of (N)LoS
[theta_k, noise_k] = get_h_k_phase_noise(sim_struct);

% set the default noise
sim_struct.channel_h_k = get_channelgain_phase_noise(theta_k, noise_k, sim_struct);
[sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, 1);

% Transmit power range
variation_max = 16;
min_power = 2;
max_power = 20;
range_power = db2pow(linspace(min_power, max_power, variation_max)) * 1e-3;

default_P_kmax = sim_struct.sim_env.P_kmax;

% energy ratio (kappa) range 
range_kappa = [0, 10];
default_kapppa = sim_struct.sim_param.kappa_m;
num_kappa = length(range_kappa);

% baseline schemes range
list_schemes = ["ps", "bs1", "bs2", "centr", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 5];

% Create result range over variation, schemes and energy ratio
avg_T_over_power_stackelberg = zeros(variation_max, num_schemes, num_kappa);
avg_compratio_over_power = zeros(variation_max, num_schemes, num_kappa, K);

legend_schemes = {'proposed scheme ', 'fixed $f_k^\mathrm{DT}$ ', 'fixed $b_k$ ', 'same ratio $(\beta = \beta_k)$ ', 'no compression $(\beta_k = 1)$ '};
added_legend = cell(1, length(calc_schemes) * num_kappa);


%% iterate over the different scenario
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    sim_struct_local.sim_env.P_kmax = range_power(var_iter) * ones(K, 1);
    
    for bs_iter = calc_schemes
        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        for kappa_iter = 1:num_kappa
            fprintf('Variation: %d/%d, Kappa %d/%d;\n', var_iter, variation_max, kappa_iter, num_kappa)
        
            % === Generate the channel fading and gain  === 
            sim_struct_local.sim_param.kappa_m = range_kappa(kappa_iter);
            sim_struct_local.channel_h_k = get_channelgain_phase_noise(theta_k, noise_k, sim_struct_local);
            [sim_struct_local.sim_env.h_k, sim_struct_local.sim_env.H_k] = get_channel_mc(sim_struct_local, 1);
            
            % === Start the monte-carlo simulation === 
            res_out = mc_evaluation(sim_struct_local);
            
            % save the simulation results 
            avg_T_over_power_stackelberg(var_iter, bs_iter, kappa_iter) = mean(res_out.T_total_stackelberg);
            avg_compratio_over_power(var_iter, bs_iter, kappa_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
    
            close all
        end
    end
end

bs_index = 1;
for kappa_iter = 1:length(range_kappa)
    for schemes_iter = 1:length(calc_schemes)
        added_legend{bs_index} = [cell2mat(legend_schemes(schemes_iter)), '$(\kappa=', num2str(range_kappa(kappa_iter)), ')$'];
        bs_index = bs_index + 1;
    end
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();
%% Plot the avg. completion time over the transmit power 
file_name = 'var_power_nlos';

base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

fig_T_over_power = figure();
for kappa_iter = 1:num_kappa
    lines_T = semilogy(range_power, avg_T_over_power_stackelberg(:, calc_schemes, kappa_iter), 'LineWidth', 1);
    hold on
    
    for lines_iter = 1:length(lines_T)
        lines_T(lines_iter).Color = color_lines(calc_schemes(lines_iter));
        lines_T(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
        lines_T(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
    end 
end

title("\textbf{The completion time over the transmit power}", ...
        "\textbf{for different baseline schemes and energy ratios}")
legend(added_legend, 'Location', 'northeast')
xlabel("transmit power $p_k$")
ylabel("max completion time")
grid on


saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

%% Plot the avg. compression ratio over the transmit power 
file_name_compratio = 'var_power_nlos_compratio';

fig_compratio_over_power = figure();
for kappa_iter = 1:num_kappa
    lines_compratio = plot(range_power, avg_compratio_over_power(:, calc_schemes, kappa_iter), 'LineWidth', 1);
    hold on

    for lines_iter = 1:length(lines_compratio)
        lines_compratio(lines_iter).Color = color_lines(calc_schemes(lines_iter));
        lines_compratio(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
        lines_compratio(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
    end 
end

title("\textbf{The avg. compression ratio over the transmit power}", ...
        "\textbf{for different baseline schemes}")
legend(added_legend, 'Location', 'northeast')
xlabel("transmit power $p_k$")
ylabel("compression ratio $\beta_k$")
grid on
ylim([0.9, ceil(max(avg_compratio_over_power(:)) * 10)/10])

saveas(gcf, fullfile(base_path, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path, file_name_compratio), 'epsc')
savefig(fullfile(base_path, file_name_compratio))

%% Save the workspace
save(fullfile(base_path, [file_name, '.mat']))