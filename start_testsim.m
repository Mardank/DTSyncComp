close all
clear

K = 4;
L = 29;
MC_max = 100;

% Load the struct
sim_struct = get_complete_struct(K);

T_total_stackelberg = zeros(MC_max, 1);
mean_T_total_stackelberg = zeros(MC_max, 1);

T_total_centralized = zeros(MC_max, 1);
meanT_total_centralized = zeros(MC_max, 1);

figure(1)
hold on

mc_iter = 1;

[sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);

while mc_iter <= MC_max
    try 
        %% Call stackelberg algorithm
        res_out = stackelberg_algorithm(sim_struct);
        
        if sim_struct.sim_setting.print_final_result
            fprintf('Stackelberg Game:\n T_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);
        end
        
        T_total_stackelberg(mc_iter) = res_out.T_opt;
        mean_T_total_stackelberg(mc_iter) = mean(T_total_stackelberg(1:mc_iter));
        plot(mc_iter, mean_T_total_stackelberg(mc_iter), 'or')
        drawnow;
        
        %% Plot the simulation results over the iterations
        if sim_struct.sim_setting.plot_results
            fig_num = 1;
            fig_out = plot_se_results(res_out.T_total_over_l, res_out.bandwidth_k_over_l, ...
                res_out.lambda_k_over_l, res_out.num_iteration, fig_num);
        end
        
        %% Update the channel
        mc_iter = mc_iter + 1;
        [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);
    catch
        % Update the channel
        [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_random_channel(sim_struct);
    end
    
end  





