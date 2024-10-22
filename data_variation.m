
close all
clear

K = 5;
sim_struct = get_complete_struct(K);


% Variation of the data size Data_k

variation_max = 21;
max_p = 0.5;
range_p = linspace(0, max_p, variation_max);
default_Data_k = sim_struct.sim_env.Data_k;

variation_slope = @(p) linspace(1-p, 1+p, K).';

% iterate over the different scenarios
var_iter = 1;

avg_T_over_Data_k_stackelberg = zeros(variation_max, 1);
avg_T_over_Data_k_centralized = zeros(variation_max, 1);
mean_Iteration_over_Data_k = zeros(variation_max, 1);

while var_iter <= variation_max
    fprintf('Variation: %d/%d;\n', var_iter, variation_max)

    sim_struct.sim_env.Data_k = default_Data_k .* variation_slope(range_p(var_iter));

    res_out = mc_evaluation(sim_struct);

    avg_T_over_Data_k_stackelberg(var_iter) = mean(res_out.T_total_stackelberg);
    avg_T_over_Data_k_centralized(var_iter) = mean(res_out.T_total_centralized);
    mean_Iteration_over_Data_k(var_iter) = mean(res_out.iteration_stackelberg);

    close all
    var_iter = var_iter + 1;
end

figure
plot(range_p, avg_T_over_Data_k_stackelberg)
hold on
plot(range_p, avg_T_over_Data_k_centralized)
legend('Stackelberg', 'Centralized')
