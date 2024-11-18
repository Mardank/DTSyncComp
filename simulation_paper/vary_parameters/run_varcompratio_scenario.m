
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 25;

variation_max = 32;
min_compratio = 1;
max_compratio = 2.5;
range_compratio = linspace(min_compratio, max_compratio, variation_max);

default_P_kmax = sim_struct.sim_env.P_kmax;

list_powers = [db2pow(10) * 1e-3, db2pow(15) * 1e-3, db2pow(20) * 1e-3];
num_powers = length(list_powers);

avg_T_over_compratio_max = zeros(variation_max, num_powers);
avg_compratio_over_compratio_max = zeros(variation_max, num_powers, K);

legend_powers = {'$p_k = 13~\mathrm{dBm}$', '$p_k = 15~\mathrm{dBm}$', '$p_k = 17~\mathrm{dBm}$'};
added_legend = cell(1, num_powers);


% iterate over the different scenario
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)
    
    % Set the maximum compression ratio
    sim_struct_local.sim_env.compression_ratio_max_k = range_compratio(var_iter) * ones(K, 1);

    for power_iter = 1:num_powers
        sim_struct_local.status_string = sprintf('\tVarMaxComp: var = %.f/%.f, power = %.f/%.f', ...
            var_iter, variation_max, power_iter, num_powers);

        sim_struct_local.sim_env.P_kmax = list_powers(power_iter);

        res_out = mc_evaluation(sim_struct_local);
    
        avg_T_over_compratio_max(var_iter, power_iter) = mean(res_out.T_total_stackelberg);
        avg_compratio_over_compratio_max(var_iter, power_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
    
        close all
    end
end

for legend_iter = 1:length(list_powers)
    added_legend{legend_iter} = cell2mat(legend_powers(legend_iter));
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

[color_lines, marker_lines, style_lines] = load_line_setting();

%% Plot the avg. completion time over the max compratio
file_name = 'var_compratio_max_powers';

base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

fig_T_over_comp_ratio_max = figure();
lines_T = plot(range_compratio, avg_T_over_compratio_max, 'LineWidth', 1);
title("\textbf{The completion time over the maximum copression ratio}", ...
        "\textbf{for different transmit powers}")
legend(added_legend, 'Location', 'northeast')
xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("max completion time")
grid on

for lines_iter = 1:length(lines_T)
    lines_T(lines_iter).Color = color_lines(calc_schemes(lines_iter));
    lines_T(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
    lines_T(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
end 

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

%% Plot the avg. compression ratio over the max compratio
file_name_compratio = 'var_compratio_max_powers_compratio';

fig_compratio_over_kappa = figure();
lines_compratio = plot(range_compratio, mean(avg_compratio_over_compratio_max, 3), 'LineWidth', 1);
title("\textbf{The avg. compression ratio over the maximum }", ...
        "\textbf{compression ratiofor different transmit powers}")
legend(added_legend, 'Location', 'southeast')
xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("compression ratio $\beta_k$")
grid on
ylim([0.9, ceil(max(avg_compratio_over_compratio_max(:)) * 10)/10])

for lines_iter = 1:length(lines_compratio)
    lines_compratio(lines_iter).Color = color_lines(calc_schemes(lines_iter));
    lines_compratio(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
    lines_compratio(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
end 

saveas(gcf, fullfile(base_path, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path, file_name_compratio), 'epsc')
savefig(fullfile(base_path, file_name_compratio))

%% Save the workspace 
save(fullfile(base_path, [file_name, '.mat']))