function res_out = mc_evaluation(sim_struct)
%MC_EVALUATION Summary of this function goes here
%   Detailed explanation goes here
    
    MC_max = sim_struct.sim_setting.MC_max;

    iteration_stackelberg = zeros(MC_max, 1);

    T_total_stackelberg = zeros(MC_max, 1);
    mean_T_total_stackelberg = zeros(MC_max, 1);
    T_total_centralized = zeros(MC_max, 1);
    mean_T_total_centralized = zeros(MC_max, 1);
    
    compression_ratio_stackelberg = zeros(MC_max, sim_struct.K);
    
    if sim_struct.sim_setting.plot_iter_result
        fig_mean_out = figure();
        hold on
    end 

    mc_iter = 1;
    
    while mc_iter <= MC_max
        try 
            %% Call stackelberg algorithm
            res_out = stackelberg_algorithm(sim_struct);
            
            if sim_struct.sim_setting.print_final_result
                fprintf('\tStackelberg Game:\n\t\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);
            end
            
            iteration_stackelberg(mc_iter) = res_out.num_iteration;
            compression_ratio_stackelberg(mc_iter, :) = res_out.result_leader_last.compression_ratio_k;

            T_total_stackelberg(mc_iter) = res_out.T_opt;
            mean_T_total_stackelberg(mc_iter) = mean(T_total_stackelberg(1:mc_iter));

            if sim_struct.sim_setting.plot_iter_result
                plot(mc_iter, mean_T_total_stackelberg(mc_iter), 'or')
                drawnow;
            end
    
            %% Test centralized algorithm
            if sim_struct.sim_setting.minmax_objective
                res_alg_centralized = centralized_problem_minmax(sim_struct);
            else 
                res_alg_centralized = centralized_problem_minsum(sim_struct);
            end 
            
            if sim_struct.sim_setting.print_final_result
                fprintf('\tCentralized:\n\t\tT_total = %f;\n', res_alg_centralized.T_opt);
            end
            
            if isnan(res_alg_centralized.T_opt) || res_alg_centralized.cvx_status == "Failed" || res_alg_centralized.cvx_status == "Inaccurate/Unbounded"
                error('The centralized_problem_minxxx failed while solving the centralized problem!')
            end
    
            T_total_centralized(mc_iter) = res_alg_centralized.T_opt;
            mean_T_total_centralized(mc_iter) = mean(T_total_centralized(1:mc_iter));

            if sim_struct.sim_setting.plot_iter_result
                plot(mc_iter, mean_T_total_centralized(mc_iter), 'ob')
                drawnow;
            end
            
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
        catch
            % Update the channel
            [h_k_new, H_k_new] = get_new_channel(sim_struct);
            sim_struct.sim_env.h_k = h_k_new;
            sim_struct.sim_env.H_k = H_k_new;
        end
    end
    
    res_out = struct( ...
        'T_total_stackelberg', T_total_stackelberg, ...
        'mean_T_total_stackelberg', mean_T_total_stackelberg, ...
        'T_total_centralized', T_total_centralized, ...
        'meanT_total_centralized', mean_T_total_centralized, ...
        'iteration_stackelberg', iteration_stackelberg, ...
        'compression_ratio_stackelberg', compression_ratio_stackelberg...
        );
    
        if sim_struct.sim_setting.plot_iter_result
            res_out.figu_mean_over_tmp = fig_mean_out;
        end
            
end  

