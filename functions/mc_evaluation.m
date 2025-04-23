function res_out = mc_evaluation(sim_struct)
%MC_EVALUATION Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    sim_struct.sim_setting.plot_iter_result = false;

    MC_max = sim_struct.sim_setting.MC_max;

    iteration_stackelberg = zeros(MC_max, 1);

    T_total_stackelberg = zeros(MC_max, 1);
    mean_T_total_stackelberg = zeros(MC_max, 1);
    
    distortion_measure_stackelberg = zeros(MC_max, 1);
    utility_leader_stackelberg = zeros(MC_max, 1);
    
    compression_ratio_stackelberg = zeros(MC_max, sim_struct.K);
    T_comp_stackelberg = zeros(MC_max, sim_struct.K);
    T_trans_stackelberg = zeros(MC_max, sim_struct.K);
    T_proc_stackelberg = zeros(MC_max, sim_struct.K);
    bandwidth_stackelberg = zeros(MC_max, sim_struct.K);
    processing_stackelberg = zeros(MC_max, sim_struct.K);
    

    if sim_struct.sim_setting.plot_iter_result
        fig_mean_out = figure();
        hold on
        xlim([0 MC_max])
    end 

    mc_iter = 1;

    sim_struct.sim_env.GU_pos = get_GU_pos_mc(sim_struct, mc_iter);
    [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);

    while mc_iter <= MC_max
        try 
            %% Call stackelberg algorithm
            res_out = stackelberg_algorithm(sim_struct);

            if sim_struct.sim_setting.print_final_result
                % fprintf('\tT_total(l = %d) = %f;\n', res_out.num_iteration, res_out.T_opt);
                if ismember(sim_struct.baseline_mode, ["centr", "wc"])
                    % fprintf('\tMC: %d/%d - T_total = %f;\n', mc_iter, MC_max, res_out.T_opt);
                    tmp = sprintf(', trials %d/%d - T_total = %.2f;\n', mc_iter, MC_max, res_out.T_opt);
                    fprintf([sim_struct.status_string, tmp])
                else
                    % fprintf('\tMC: %d/%d - T_total(l = %d) = %f;\n', mc_iter, MC_max, res_out.num_iteration, res_out.T_opt);
                    tmp = sprintf(', trials %d/%d - T_total(l = %d) = %.2f;\n', mc_iter, MC_max, res_out.num_iteration, res_out.T_opt);
                    fprintf([sim_struct.status_string, tmp])
                end
            end
            
            if sim_struct.sim_setting.plot_iter_result
                figure(1)
                plot(mc_iter, res_out.T_opt, "o")
            end 

            if ~ismember(sim_struct.baseline_mode, ["centr", "wc"])
                iteration_stackelberg(mc_iter) = res_out.num_iteration;
            end
                
            compression_ratio_stackelberg(mc_iter, :) = res_out.result_leader_last.compression_ratio_k;
            T_comp_stackelberg(mc_iter, :) = res_out.result_leader_last.T_compression_k;
            T_trans_stackelberg(mc_iter, :) = res_out.result_leader_last.T_transmission_k;
            T_proc_stackelberg(mc_iter, :) = res_out.result_leader_last.T_processing_k;
            
            bandwidth_stackelberg(mc_iter, :) = res_out.result_leader_last.bandwidth_k;
            processing_stackelberg(mc_iter, :) = res_out.result_leader_last.processing_freq_server_k;

            T_total_stackelberg(mc_iter) = res_out.T_opt;
            mean_T_total_stackelberg(mc_iter) = mean(T_total_stackelberg(1:mc_iter));
            
            distortion_measure_stackelberg(mc_iter) = res_out.distortion_measure;
            utility_leader_stackelberg(mc_iter) = res_out.utility_leader;

            %% Update the channel
            mc_iter = mc_iter + 1;
            
            sim_struct.sim_env.GU_pos = get_GU_pos_mc(sim_struct, mc_iter);
            [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);
    
        catch
            % Update the channel
            [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_random_channel(sim_struct);
        end
    end
    
    res_out = struct( ...
        'T_total_stackelberg', T_total_stackelberg, ...
        'distortion_measure_stackelberg', distortion_measure_stackelberg, ...
        'utility_leader_stackelberg', utility_leader_stackelberg, ...
        'mean_T_total_stackelberg', mean_T_total_stackelberg, ...
        'iteration_stackelberg', iteration_stackelberg, ...
        'T_comp_stackelberg', T_comp_stackelberg, ...
        'T_trans_stackelberg', T_trans_stackelberg, ...
        'T_proc_stackelberg', T_proc_stackelberg, ...
        'compression_ratio_stackelberg', compression_ratio_stackelberg, ...
        'bandwidth_stackelberg', bandwidth_stackelberg, ...
        'processing_stackelberg', processing_stackelberg ...
        );
    
        if sim_struct.sim_setting.plot_iter_result
            res_out.figu_mean_over_tmp = fig_mean_out;
        end 
end  

