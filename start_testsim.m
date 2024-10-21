close all
clear

rng(6, 'twister')

K = 4;
L = 29;
MC_max = 100;

% Load the struct
sim_struct = get_complete_struct(K);
sim_struct.sim_param.B = sim_struct.sim_param.B * 1e6;

T_total_stackelberg = zeros(MC_max, 1);
mean_T_total_stackelberg = zeros(MC_max, 1);
T_total_centralized = zeros(MC_max, 1);
meanT_total_centralized = zeros(MC_max, 1);

figure(1)
hold on

mc_iter = 1;

while mc_iter <= MC_max
    % try 
        %% Call stackelberg algorithm
        res_out = stackelberg_algorithm(sim_struct);
        sim_struct.sim_param.B
        if sim_struct.sim_setting.print_final_result
            fprintf('Stackelberg Game:\n T_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);
        end
        
        T_total_stackelberg(mc_iter) = res_out.T_opt;
        mean_T_total_stackelberg(mc_iter) = mean(T_total_stackelberg(1:mc_iter));
        plot(mc_iter, mean_T_total_stackelberg(mc_iter), 'or')
        drawnow;
        
        %% Test centralized algorithm
        if sim_struct.sim_setting.minmax_objective
            res_alg_centralized = centralized_problem_minmax(sim_struct);
        else 
            res_alg_centralized = centralized_problem_minsum(sim_struct);
        end 
        
        if sim_struct.sim_setting.print_final_result
            fprintf('Centralized:\n T_total = %f;\n', res_alg_centralized.T_opt);
        end
        
        if isnan(res_alg_centralized.T_opt)
            error('The centralized_problem_minsum failed while solving the centralized problem!')
        end

        T_total_centralized(mc_iter) = res_alg_centralized.T_opt;
        meanT_total_centralized(mc_iter) = mean(T_total_centralized(1:mc_iter));
        plot(mc_iter, meanT_total_centralized(mc_iter), 'ob')
        drawnow;
        
        %% Plot the simulation results over the iterations
        if sim_struct.sim_setting.plot_results
            fig_num = 1;
            fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
                res_out.lambda_k_over_l, res_out.num_iteration, fig_num);
        end
        
        %% Update the channel
        [h_k_new, H_k_new] = get_new_channel(sim_struct);
        sim_struct.sim_env.h_k = h_k_new;
        sim_struct.sim_env.H_k = H_k_new;

        mc_iter = mc_iter + 1;
    % catch
        % Update the channel
    %     [h_k_new, H_k_new] = get_new_channel(sim_struct);
    %     sim_struct.sim_env.h_k = h_k_new;
    %     sim_struct.sim_env.H_k = H_k_new;
    % end
    
end  





