
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 20;

num_variation = 7;
min_compratio = 1;
max_compratio = 2.5;
range_compratio = linspace(min_compratio, max_compratio, num_variation);

default_P_kmax = sim_struct.sim_env.P_kmax;

list_powers = [db2pow(10) * 1e-3, db2pow(15) * 1e-3, db2pow(20) * 1e-3];
num_powers = length(list_powers);

avg_T_over_compratio_max = zeros(num_variation, num_powers);
legend_powers = {'$p_k = 13~\mathrm{dBm}$', '$p_k = 15~\mathrm{dBm}$', '$p_k = 17~\mathrm{dBm}$'};
added_legend = cell(1, num_powers);


% iterate over the different scenario
power_index = 1;
for transmit_powr = list_powers
    sim_struct.sim_env.P_kmax = transmit_powr;
    added_legend{power_index} = cell2mat(legend_powers(power_index));

    var_iter = 1;
    while var_iter <= num_variation
        fprintf('Variation: %d/%d;\n', var_iter, num_variation)
        
        sim_struct.sim_env.compression_ratio_max_k = range_compratio(var_iter) * ones(K, 1);
        res_out = mc_evaluation(sim_struct);
    
        avg_T_over_compratio_max(var_iter, power_index) = mean(res_out.T_total_stackelberg);
    
        close all
        var_iter = var_iter + 1;
    end

    power_index = power_index + 1;
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

file_name = 'var_compratio_max_powers';
base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

figure
plot(range_compratio, avg_T_over_compratio_max, 'LineWidth', 1)
title("The completion time over the maximum copression ratio", ...
    "for different transmit powers")
legend(added_legend, 'Location', 'northeast')
xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("max completion time")
grid on

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

save(fullfile(base_path, [file_name, '.mat']))