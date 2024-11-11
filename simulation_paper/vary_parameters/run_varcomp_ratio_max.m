
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 10;

num_variation = 5;
min_compratio = 1;
max_compratio = 2.5;
range_power = linspace(min_compratio, max_compratio, num_variation);

default_compratio_max_k = sim_struct.sim_env.compression_ratio_max_k;

list_schemes = ["ps", "bs1", "bs3", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 4];

avg_T_over_compratio_max = zeros(num_variation, num_schemes);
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
        
        sim_struct.sim_env.compression_ratio_max_k = range_power(var_iter) * ones(K, 1);
        res_out = mc_evaluation(sim_struct);
    
        avg_T_over_compratio_max(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
    
        close all
        var_iter = var_iter + 1;
    end

    bs_index = bs_index + 1;
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

file_name = 'var_compratio_max';
base_path = fullfile("results", "vary_parameters", file_name);
gen_output_folder(base_path)

figure
plot(range_power, avg_T_over_compratio_max(:, calc_schemes), 'LineWidth', 1)
legend(added_legend, 'Location', 'northeast')
xlabel("max compression ratio $\beta^\mathrm{max}$")
ylabel("max completion time")
grid on

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

save(fullfile(base_path, [file_name, '.mat']))