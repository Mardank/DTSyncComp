
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 10;


variation_max = 8;
max_p = 0.75;
range_p = linspace(0, max_p, variation_max);

% baseline schemes range
list_schemes = ["ps", "bs1", "bs2", "bs3", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 4, 5];

default_Data_k = sim_struct.sim_env.Data_k;
default_P_kmax = sim_struct.sim_env.P_kmax;
default_compression_freq_k = sim_struct.sim_env.compression_freq_k;
default_complexity_k = sim_struct.sim_env.complexity_k;

variation_slope = @(p) linspace(1-p, 1+p, K).';

% iterate over the different scenarios
avg_T_over_slope_stackelberg = zeros(variation_max, num_schemes);
mean_Iteration_over_slope = zeros(variation_max, num_schemes);
avg_compratio_over_slope = zeros(variation_max, num_schemes, K);

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));

cvx_begin; cvx_end;

parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Variation: %d/%d;\n', var_iter, variation_max)
  
    % sim_struct.sim_env.Data_k = default_Data_k .* variation_slope(range_p(var_iter));
    sim_struct_local.sim_env.P_kmax = default_P_kmax .* variation_slope(range_p(var_iter));
    % sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* variation_slope(range_p(var_iter));
    % sim_struct.sim_env.complexity_k = default_complexity_k .* variation_slope(range_p(var_iter));
    
    bs_index = 1;
    for bs_iter = 1:num_schemes
        sim_struct_local.status_string = sprintf('\tVarPowerSlope: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));
    
        sim_struct_local.baseline_mode = list_schemes(bs_iter);
  
        res_out = mc_evaluation(sim_struct_local);
    
        avg_T_over_slope_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_compratio_over_slope(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        mean_Iteration_over_slope(var_iter, bs_iter) = mean(res_out.iteration_stackelberg);
    
        close all
        bs_index = bs_index + 1;
    end
end

for schemes_iter = 1:length(calc_schemes)
    added_legend{schemes_iter} = cell2mat(legend_schemes(calc_schemes(schemes_iter)));
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

%% Plot the avg. completion time over the slope
file_name = 'variation_diversity';

base_path = fullfile("results", file_name);
gen_output_folder(base_path)

figure
plot(linspace(0, 2*max_p/(K-1), variation_max), avg_T_over_slope_stackelberg(:, calc_schemes), 'LineWidth', 1)
legend(added_legend, 'Location', 'northwest')
xlabel("difference in $p_k$")
ylabel("max completion time")
grid on

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

%% Plot the avg. compression ratio over the energy ratio 
file_name_compratio = 'variation_diversity_compratio';

fig_compratio_over_kappa = figure();
plot(linspace(0, 2*max_p/(K-1), variation_max), avg_compratio_over_slope(:, calc_schemes), 'LineWidth', 1)
title("\textbf{The avg. compression ratio over the slope}", ...
        "\textbf{for different baseline schemes}")
legend(added_legend, 'Location', 'northeast')
xlabel("difference in $p_k$")
ylabel("compression ratio $\beta_k$")
grid on
ylim([0.9, ceil(max(avg_compratio_over_slope(:)) * 10)/10])

saveas(gcf, fullfile(base_path, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path, file_name_compratio), 'epsc')
savefig(fullfile(base_path, file_name_compratio))

%% Save the workspace
save(fullfile(base_path, [file_name, '.mat']))