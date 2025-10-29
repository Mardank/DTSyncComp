function res_out = mc_evaluation(sim_struct)
%MC_EVALUATION Monte Carlo evaluation of the Stackelberg pipeline
%   Runs multiple trials with varying channels/positions and records key
%   metrics (completion time, distortion, utility, per-user allocations).
%
%   INPUT:
%   -> sim_struct - Complete simulation struct (see get_complete_struct)
%
%   OUTPUT:
%   -> res_out - Struct with MC trajectories and aggregates:
%       - T_total_stackelberg: per-trial total completion time [MC×1]
%       - distortion_measure_stackelberg: per-trial distortion metric [MC×1]
%       - utility_leader_stackelberg: per-trial leader utility [MC×1]
%       - mean_T_total_stackelberg: running mean of T_total [MC×1]
%       - iteration_stackelberg: iterations used (non-baseline modes) [MC×1]
%       - T_comp_stackelberg: compression times per user and trial [MC×K]
%       - T_trans_stackelberg: transmission times per user and trial [MC×K]
%       - T_proc_stackelberg: processing times per user and trial [MC×K]
%       - compression_ratio_stackelberg: β per user and trial [MC×K]
%       - bandwidth_stackelberg: bandwidth per user and trial [MC×K]
%       - processing_stackelberg: server freq per user and trial [MC×K]
%       - figu_mean_over_tmp: optional handle to running-mean figure

    % ==== MC settings ====
    MC_max = sim_struct.sim_setting.MC_max;

    % ==== Allocate result buffers (per-trial and per-user) ====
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
    
    iteration_stackelberg = zeros(MC_max, 1);
    runtimes_cvx = zeros(MC_max, 1);
    runtimes_stackelberg = zeros(MC_max, 1);

    % Store the last result struct from the final trial only
    result_leader_last = [];
    
    % ==== Initialize first MC realization (positions, channels) ====
    mc_iter = 1;
    sim_struct.sim_env.GU_pos = get_GU_pos_mc(sim_struct, mc_iter);
    [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);

    if sim_struct.sim_setting.save_runtimes
        cvx_begin; cvx_end;
        % cvx_tic;
    end

    % ==== Main MC loop ====
    while mc_iter <= MC_max
        % try 
            %% Run Stackelberg (or baseline) algorithm for current realization
            if sim_struct.sim_setting.save_runtimes
                tic;
            end
            
            res_out = stackelberg_algorithm(sim_struct);

            if sim_struct.sim_setting.save_runtimes
                stackelberg_toc = toc;
            end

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
            
            T_total_stackelberg(mc_iter) = res_out.T_opt;
    
            distortion_measure_stackelberg(mc_iter) = res_out.distortion_measure;
            utility_leader_stackelberg(mc_iter) = res_out.utility_leader;
            mean_T_total_stackelberg(mc_iter) = mean(T_total_stackelberg(1:mc_iter));

            if ~ismember(sim_struct.baseline_mode, ["centr", "wc"])
                iteration_stackelberg(mc_iter) = res_out.num_iteration;
            end
            if sim_struct.sim_setting.save_runtimes && isfield(res_out, 'runtimes_over_l')
                runtimes_cvx(mc_iter) = mean(res_out.runtimes_over_l);
                runtimes_stackelberg(mc_iter) =  stackelberg_toc;
            end

            T_comp_stackelberg(mc_iter, :) = res_out.result_leader_last.T_compression_k;
            T_trans_stackelberg(mc_iter, :) = res_out.result_leader_last.T_transmission_k;
            T_proc_stackelberg(mc_iter, :) = res_out.result_leader_last.T_processing_k;
            
            compression_ratio_stackelberg(mc_iter, :) = res_out.result_leader_last.compression_ratio_k;
            bandwidth_stackelberg(mc_iter, :) = res_out.result_leader_last.bandwidth_k;
            processing_stackelberg(mc_iter, :) = res_out.result_leader_last.processing_freq_server_k;
            
            % Store the result_leader_last struct only from the final iteration
            if mc_iter == MC_max
                result_leader_last = res_out.result_leader_last;
            end

            %% Advance to next MC trial and refresh realization
            mc_iter = mc_iter + 1;
            
            sim_struct.sim_env.GU_pos = get_GU_pos_mc(sim_struct, mc_iter);
            [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_channel_mc(sim_struct, mc_iter);
    
        % catch
        %     % In case of any runtime issue, refresh channels randomly and continue
        %     [sim_struct.sim_env.h_k, sim_struct.sim_env.H_k] = get_random_channel(sim_struct);
        % end
    end
    
    % ==== Calculate average number of iterations ====
    % Only calculate for non-baseline modes (where iterations are recorded)
    if ~ismember(sim_struct.baseline_mode, ["centr", "wc"])
        avg_iterations = mean(iteration_stackelberg(iteration_stackelberg > 0));
    else
        avg_iterations = NaN; % Not applicable for baseline modes
    end
    
    % ==== Package results ====
    res_out = struct( ...
        'T_total_stackelberg', T_total_stackelberg, ... % Total completion time per trial
        'distortion_measure_stackelberg', distortion_measure_stackelberg, ... % Distortion per trial
        'utility_leader_stackelberg', utility_leader_stackelberg, ... % Utility per trial
        'mean_T_total_stackelberg', mean_T_total_stackelberg, ... % Running mean of T_total
        'iteration_stackelberg', iteration_stackelberg, ... % Iterations used (non-baseline)
        'avg_iterations', avg_iterations, ... % Average number of iterations
        'result_leader_last', result_leader_last, ... % Last leader result from final trial
        'T_comp_stackelberg', T_comp_stackelberg, ... % Compression times per user/trial
        'T_trans_stackelberg', T_trans_stackelberg, ... % Transmission times per user/trial
        'T_proc_stackelberg', T_proc_stackelberg, ... % Processing times per user/trial
        'compression_ratio_stackelberg', compression_ratio_stackelberg, ... % β per user/trial
        'bandwidth_stackelberg', bandwidth_stackelberg, ... % Bandwidth per user/trial
        'processing_stackelberg', processing_stackelberg ... % Server freq per user/trial
        );

        if sim_struct.sim_setting.save_runtimes
            res_out.runtimes_cvx = runtimes_cvx;
            res_out.runtimes_stackelberg = runtimes_stackelberg;
        end
            
end  

