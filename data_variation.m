
close all
clear

K = 4;
sim_struct = get_complete_struct(K);
sim_struct.sim_setting.plot_iter_result = false;
sim_struct.sim_setting.MC_max = 10;


variation_max = 10;
max_p = 0.75;
range_p = linspace(0, max_p, variation_max);

default_Data_k = sim_struct.sim_env.Data_k;
default_P_kmax = sim_struct.sim_env.P_kmax;
default_compression_freq_k = sim_struct.sim_env.compression_freq_k;
default_complexity_k = sim_struct.sim_env.complexity_k;

variation_slope = @(p) linspace(1-p, 1+p, K).';

% iterate over the different scenarios
avg_T_over_Data_k_stackelberg = zeros(variation_max, 4);
mean_Iteration_over_Data_k = zeros(variation_max, 4);

for bs_iter = 1:4
        if bs_iter == 2 
            sim_struct.baseline_mode = "bs1";
        end
        if bs_iter == 3 
            sim_struct.baseline_mode = "bs2";
        end
        if bs_iter == 4
            sim_struct.baseline_mode = "bs3";
        end 
        if bs_iter == 5
            sim_struct.baseline_mode = "wc";
        end 

        var_iter = 1;

        while var_iter <= variation_max
            fprintf('Variation: %d/%d;\n', var_iter, variation_max)
            
            % sim_struct.sim_env.Data_k = default_Data_k .* variation_slope(range_p(var_iter));
            sim_struct.sim_env.P_kmax = default_P_kmax .* variation_slope(range_p(var_iter));
            % sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* variation_slope(range_p(var_iter));
            % sim_struct.sim_env.complexity_k = default_complexity_k .* variation_slope(range_p(var_iter));
        
            res_out = mc_evaluation(sim_struct);
        
            avg_T_over_Data_k_stackelberg(var_iter, bs_iter) = mean(res_out.T_total_stackelberg);
            mean_Iteration_over_Data_k(var_iter, bs_iter) = mean(res_out.iteration_stackelberg);
        
            close all
            var_iter = var_iter + 1;
        end
end

set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaulttextinterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');

figure
plot(linspace(0, 2*max_p/(K-1), variation_max), avg_T_over_Data_k_stackelberg, 'LineWidth', 1)
legend({'proposed scheme', 'fixed $f_k^\mathrm{DT}$', 'same ratio $(\beta = \beta_k)$', 'no compression $(\beta_k = 1)$'}, 'Location', 'northwest')
xlabel("difference in $p_k$")
ylabel("max completion time")
grid on

base_path = fullfile("results", "variation_diversity");
gen_output_folder(base_path)

saveas(gcf, fullfile(base_path, 'variation_diversity.png'))
saveas(gcf, fullfile(base_path, 'variation_diversity'), 'epsc')
savefig(fullfile(base_path, 'variation_diversity'))

fullfile(base_path, 'variation_diversity')