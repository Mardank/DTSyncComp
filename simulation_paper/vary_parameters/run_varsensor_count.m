
close all
clear

min_sensor = 4;
max_sensor = 13;

sim_struct = get_complete_struct(max_sensor);
sim_struct.sim_env = get_env_struct(min_sensor, sim_struct.sim_param);
sim_struct.K = min_sensor;

sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 100;

spacing_sensor = 1;
range_sensor = min_sensor:spacing_sensor:max_sensor;
num_variation = length(range_sensor);

list_schemes = ["ps", "bs1", "bs3", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1];

avg_T_over_sensors = zeros(num_variation, num_schemes);
legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));


% iterate over the different scenario
bs_index = 1;
for bs_iter = calc_schemes
    sim_struct.baseline_mode = list_schemes(bs_iter);
    added_legend{bs_index} = cell2mat(legend_schemes(bs_iter));

    var_iter = 1;
    while var_iter <= num_variation
        fprintf('Variation: %d/%d;\n', var_iter, num_variation)
        
        if var_iter >= 2
            sim_struct.K = range_sensor(var_iter);
            sim_struct.sim_env = get_env_struct(sim_struct.K, sim_struct.sim_param);
        end
        
        res_out = mc_evaluation(sim_struct);
    
        avg_T_over_sensors(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
    
        close all
        var_iter = var_iter + 1;
    end

    bs_index = bs_index + 1;
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

file_name = 'var_sensor';
base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

figure
plot(range_sensor, avg_T_over_sensors(:, calc_schemes), 'LineWidth', 1)
legend(added_legend, 'Location', 'northeast')
xlabel("number of sensors")
ylabel("max completion time")
grid on

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

save(fullfile(base_path, [file_name, '.mat']))