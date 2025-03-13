
% close all
clear

% rng(2, 'twister')
% rng(8, "twister") 

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 200;
sim_struct.sim_setting.t_step_min = 1e-8;

variation_max = 16;
min_bandwidth = 100;
max_bandwidth = sim_struct.sim_param.B;

range_bandwidth = logspace(log10(min_bandwidth), log10(max_bandwidth), variation_max);

default_P_kmax = sim_struct.sim_env.P_kmax;

list_schemes = ["ps", "bs1", "bs2", "bs3", "1comp", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1];

avg_T_over_bandwidth_stackelberg = zeros(variation_max, num_schemes);
avg_compratio_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_procDT_over_bandwidth = zeros(variation_max, num_schemes, K);

avg_T_comp_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_T_trans_over_bandwidth = zeros(variation_max, num_schemes, K);
avg_T_proc_over_bandwidth = zeros(variation_max, num_schemes, K);

legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', 'fixed $f_k^\mathrm{DT}$ and $b_k$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));


%% iterate over the parameter
parfor var_iter = 1:variation_max
    sim_struct_local = sim_struct;
    fprintf('Started VarBandwidth: %d/%d;\n', var_iter, variation_max)

    % Set the bandwidth
    sim_struct_local.sim_param.B = range_bandwidth(var_iter);

    % Vary over the baseline schemes
    bs_index = 1;
    for bs_iter = calc_schemes
        sim_struct_local.status_string = sprintf('\tVarBandwidth: iter = %.f/%.f, schemes = %.f/%.f', ...
            var_iter, variation_max, bs_index, length(calc_schemes));

        sim_struct_local.baseline_mode = list_schemes(bs_iter);

        res_out = mc_evaluation_centr(sim_struct_local);
    
        avg_T_over_bandwidth_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
        avg_compratio_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.compression_ratio_stackelberg, 1);
        avg_procDT_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.processing_stackelberg, 1);

        avg_T_comp_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_comp_stackelberg, 1);
        avg_T_trans_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_trans_stackelberg, 1);
        avg_T_proc_over_bandwidth(var_iter, bs_iter, :) = mean(res_out.T_proc_stackelberg, 1);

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

%% Plot the avg. completion time over the bandwidth
file_name = 'var_bandwidth';

base_path = fullfile("results_centr", "vary_parameters", file_name);
gen_output_folder(base_path)

fig_T_over_bandwidth = figure(1);
lines_T = semilogx(range_bandwidth, avg_T_over_bandwidth_stackelberg(:, calc_schemes), ...
    'LineWidth', 1.5);
% title("\textbf{The completion time over the bandwidth}", ...
%         "\textbf{for different baseline schemes}")
legend(added_legend, 'Location', 'northeast')
xlabel("bandwidth $B$ [Hz]")
ylabel("max completion time")
grid on

fontsize(fig_T_over_bandwidth, scale=1.2)

for lines_iter = 1:length(lines_T)
    lines_T(lines_iter).Color = color_lines(calc_schemes(lines_iter));
    lines_T(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
    lines_T(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
end 

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

%% Plot the avg. compression ratio over the bandwidth
file_name_compratio = 'var_bandwidth_compratio';

fig_compratio_over_bandwidth = figure(2);
lines_compratio = semilogx(range_bandwidth, mean(avg_compratio_over_bandwidth(:, calc_schemes, :), 3), ...
    'LineWidth', 1);
% title("\textbf{The avg. compression ratio over the bandwidth}", ...
%         "\textbf{for different baseline schemes}")
legend(added_legend, 'Location', 'best')
xlabel("bandwidth $B$ [Hz]")
ylabel("compression ratio $\beta_k$")
grid on
ylim([0.9, ceil(max(avg_compratio_over_bandwidth(:)) * 10)/10])

fontsize(fig_compratio_over_bandwidth, scale=1.2)

for lines_iter = 1:length(lines_compratio)
    lines_compratio(lines_iter).Color = color_lines(calc_schemes(lines_iter));
    lines_compratio(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
    lines_compratio(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
end 

saveas(gcf, fullfile(base_path, [file_name_compratio, '.png']))
saveas(gcf, fullfile(base_path, file_name_compratio), 'epsc')
savefig(fullfile(base_path, file_name_compratio))

%% Plot each phase of the completion time over the bandwidth
file_name_time_area = 'var_bandwidth_time_area';

fig_time_area = figure(3);

subplot(2, 1, 1)
scheme_plot = 1;
avg_time_over_bandwidth = [mean(avg_T_comp_over_bandwidth(:, scheme_plot, :), 3), ...
    mean(avg_T_trans_over_bandwidth(:, scheme_plot, :), 3), ...
    mean(avg_T_proc_over_bandwidth(:, scheme_plot, :), 3)];

area(range_bandwidth, avg_time_over_bandwidth)
legend({"$T_k^\mathrm{comp}$", "$T_k^\mathrm{tr}$", "$T_k^\mathrm{DT}$"})
xlabel("bandwidth $B$ [Hz]")


subplot(2, 1, 2)
scheme_plot = 2;
avg_time_over_bandwidth = [mean(avg_T_comp_over_bandwidth(:, scheme_plot, :), 3), ...
    mean(avg_T_trans_over_bandwidth(:, scheme_plot, :), 3), ...
    mean(avg_T_proc_over_bandwidth(:, scheme_plot, :), 3)];

area(range_bandwidth, avg_time_over_bandwidth)
legend({"$T_k^\mathrm{comp}$", "$T_k^\mathrm{tr}$", "$T_k^\mathrm{DT}$"})
xlabel("bandwidth $B$ [Hz]")

saveas(gcf, fullfile(base_path, [file_name_time_area, '.png']))
saveas(gcf, fullfile(base_path, file_name_time_area), 'epsc')
savefig(fullfile(base_path, file_name_time_area))


%% Save the workspace
save(fullfile(base_path, [file_name, '.mat']))