
close all
clear

min_sensor = 4;
max_sensor = 4 * 1e3;

sim_struct = get_complete_struct(max_sensor);
sim_struct.sim_param.P_kmax_equal = sim_struct.sim_param.P_kmax_equal * 0.5;

sim_struct.sim_env = get_env_struct(min_sensor, sim_struct.sim_param);
sim_struct.K = min_sensor;

sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 5;

variation_max = 8 * 4;
range_sensor = round(linspace(min_sensor, max_sensor, variation_max));
variation_max = length(range_sensor);

list_schemes = ["ps", "bs1", "bs2", "bs3", "centr", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1];

avg_T_over_sensors = zeros(variation_max, num_schemes);
avg_compratio_over_compratio_max = zeros(variation_max, num_schemes);

avg_bandwidth_over_compratio_max = zeros(variation_max, num_schemes);
avg_processing_over_compratio_max = zeros(variation_max, num_schemes);

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));


% iterate over the different scenario
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started Variter: %d/%d;\n', var_iter, variation_max)

    if var_iter >= 2
        sim_struct_local.K = range_sensor(var_iter);
        sim_struct_local.sim_env = get_env_struct(sim_struct_local.K, sim_struct_local.sim_param);
    end

    sim_struct_local.sim_env.compression_ratio_max_k = 1.58 * ones(range_sensor(var_iter), 1);

    
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarSensor: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);
        
        res_out = mc_evaluation(sim_struct_local);
    
        avg_T_over_sensors(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_compratio_over_compratio_max(var_iter, bs_iter) = mean(res_out.compression_ratio_stackelberg(:));
    
        avg_bandwidth_over_compratio_max(var_iter, bs_iter) = mean(res_out.bandwidth_stackelberg(:));
        avg_processing_over_compratio_max(var_iter, bs_iter) = mean(res_out.processing_stackelberg(:));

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

[color_lines, marker_lines, style_lines] = load_line_setting();

%% Plot the avg. completion time over the number of sensors
file_name = 'var_sensor';
base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

figure
lines_T = plot(range_sensor, avg_T_over_sensors(:, calc_schemes), 'LineWidth', 1);
title("\textbf{The completion time over the number of sensors}")
legend(added_legend, 'Location', 'northeast')
xlabel("number of sensors $K$")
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
file_name_compratio = 'var_sensor_max_compratio';

fig_compratio_over_kappa = figure();
lines_compratio = plot(range_sensor, avg_compratio_over_compratio_max(:, calc_schemes), 'LineWidth', 1);
title("\textbf{The avg. compression ratio over the number of sensors}")
legend(added_legend, 'Location', 'east')
xlabel("number of sensors $K$")
ylabel("compression ratio $\beta_k$")
grid on
% ylim([floor(max(avg_compratio_over_compratio_max(:)) * 10)/10, ...
%     ceil(max(avg_compratio_over_compratio_max(:)) * 10)/10])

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