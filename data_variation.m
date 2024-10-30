
close all
clear

K = 4;
sim_struct = get_complete_struct(K);


% Variation of the data size Data_k

variation_max = 15;
max_p = 0.75;
range_p = linspace(0, max_p, variation_max);

default_P_kmax = sim_struct.sim_env.P_kmax;
default_compression_freq_k = sim_struct.sim_env.compression_freq_k;
default_complexity_k = sim_struct.sim_env.complexity_k;

variation_slope = @(p) linspace(1-p, 1+p, K).';

% iterate over the different scenarios
var_iter = 1;

avg_T_over_Data_k_stackelberg = zeros(variation_max, 2);
avg_T_over_Data_k_centralized = zeros(variation_max, 2);
mean_Iteration_over_Data_k = zeros(variation_max, 2);

while var_iter <= variation_max
    fprintf('Variation: %d/%d;\n', var_iter, variation_max)

    sim_struct.sim_env.P_kmax = default_P_kmax .* variation_slope(range_p(var_iter));
    sim_struct.sim_env.compression_freq_k = default_compression_freq_k .* variation_slope(range_p(var_iter));
    sim_struct.sim_env.complexity_k = default_complexity_k .* variation_slope(range_p(var_iter));

    res_out = mc_evaluation(sim_struct);

    avg_T_over_Data_k_stackelberg(var_iter) = mean(res_out.T_total_stackelberg);
    avg_T_over_Data_k_centralized(var_iter) = mean(res_out.T_total_centralized);
    mean_Iteration_over_Data_k(var_iter) = mean(res_out.iteration_stackelberg);

    close all
    var_iter = var_iter + 1;
end

figure
plot(linespec(0, 2*max_p/(K-1), variation_max), avg_T_over_Data_k_stackelberg)
legend('completion time')

base_path = fullfile("results", "variation_diversity");
gen_output_folder(base_path)

saveas(gcf, fullfile(base_path, 'variation_diversity.png'))
saveas(gcf, fullfile(base_path, 'variation_diversity'), 'epsc')
savefig(fullfile(base_path, 'variation_diversity'))
