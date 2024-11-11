
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 3;

variation_max = 10;
min_power = 2;
max_power = 20;
range_power = db2pow(linspace(min_power, max_power, variation_max)) * 1e-3;

default_P_kmax = sim_struct.sim_env.P_kmax;

list_schemes = ["ps", "bs1", "bs2", "bs3", "wc"];
num_schemes = length(list_schemes);

calc_schemes = [1, 2, 5];

avg_T_over_power_stackelberg = zeros(variation_max, num_schemes);
legend_schemes = {'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'fixed $b_k$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'};
added_legend = cell(1, length(calc_schemes));


% iterate over the different scenario
bs_index = 1;
for bs_iter = calc_schemes
    sim_struct.baseline_mode = list_schemes(bs_iter);
    added_legend{bs_index} = cell2mat(legend_schemes(bs_iter));

    var_iter = 1;
    while var_iter <= variation_max
        fprintf('Variation: %d/%d;\n', var_iter, variation_max)
        
        sim_struct.sim_env.P_kmax = range_power(var_iter) * ones(K, 1);
        res_out = mc_evaluation(sim_struct);
    
        avg_T_over_power_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
    
        close all
        var_iter = var_iter + 1;
    end

    bs_index = bs_index + 1;
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

file_name = 'var_power';
base_path = fullfile("results", "vary_parameters", "var_power");
gen_output_folder(base_path)

figure
semilogy(range_power, avg_T_over_power_stackelberg(:, calc_schemes), 'LineWidth', 1)
legend(added_legend, 'Location', 'northeast')
xlabel("transmit power $p_k$")
ylabel("max completion time")
grid on



saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
savefig(fullfile(base_path, file_name))

save(fullfile(base_path, [file_name, '.mat']))