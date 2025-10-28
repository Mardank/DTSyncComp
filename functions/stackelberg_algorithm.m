function res_out = stackelberg_algorithm(sim_struct)
%STACKELBERG_ALGORITHM Leader–follower optimization with dual updates
%   Runs the Stackelberg loop: leader optimizes allocations, followers
%   induce subgradients via best-responses, duals updated by ascent.
%
%   INPUT:
%   -> sim_struct - Complete simulation struct (env, params, settings)
%
%   OUTPUT:
%   -> res_out - Struct with final outcome and iteration traces
    
    K = sim_struct.K;
    L = sim_struct.sim_setting.L_max;

    lambda_init = ones(sim_struct.K, sim_struct.sim_param.dim_lambda_k) * sim_struct.sim_param.lambda_init_const;
    lambda_init = lambda_init .* (rand(sim_struct.K, sim_struct.sim_param.dim_lambda_k) + 0.5);
    lambda_init(lambda_init == 0) = 1;
    lambda_k = lambda_init .* ones(K, 1);
    
    lambda_k_over_l = zeros(K, sim_struct.sim_param.dim_lambda_k, L+1);
    lambda_k_over_l(:, :, 1) = lambda_k;
    
    T_total_over_l = zeros(1, L);
    distortion_measure_l = zeros(1, L);
    utility_leader_l = zeros(1, L);

    runtimes_over_l = zeros(1, L);

    rate_k_over_l = zeros(K, L);
    bandwidth_k_over_l = zeros(K, L);
    processing_freq_server_k_over_l = zeros(K, L);
    
    % ==== Outer Stackelberg loop ====
    for l_iter = 1:L
        %% Leader optimization problem (choose formulation/baseline)
        if sim_struct.baseline_mode == "bs1"            
            sim_struct.sim_setting.fixed_bandwidth_k = false;
            sim_struct.sim_setting.fixed_processing_freq_server_k = true;

            % Baseline 1: fixed processing, optimize bandwidth
            result_leader = leader_opt_problem_minmax_bs1(lambda_k, sim_struct);
        elseif sim_struct.baseline_mode == "bs2"            
            sim_struct.sim_setting.fixed_bandwidth_k = true;
            sim_struct.sim_setting.fixed_processing_freq_server_k = false;

            % Baseline 2: fixed bandwidth, optimize processing
            result_leader = leader_opt_problem_minmax_bs2(lambda_k, sim_struct);
        elseif sim_struct.baseline_mode == "bs3"
            sim_struct.sim_setting.fixed_bandwidth_k = true;
            sim_struct.sim_setting.fixed_processing_freq_server_k = true;
            
            % Baseline 3: fixed bandwidth and processing
            result_leader = leader_opt_problem_minmax_bs3(lambda_k, sim_struct);
        elseif sim_struct.baseline_mode == "centr"
            result_leader = centralized_problem_minmax(sim_struct);

            distortion_measure_l(l_iter) = result_leader.distortion_measure;
            utility_leader_l(l_iter) = result_leader.utility_leader;


            if sim_struct.sim_setting.save_runtimes && isfield(result_leader, 'cvx_run_time')
                runtimes_over_l(l_iter) = result_leader.cvx_run_time;
            end
        
            break
        elseif sim_struct.baseline_mode == "wc"
            compression_ratio_fixed = ones(K, 1);
            result_leader = leader_opt_problem_minmax_wc(compression_ratio_fixed, sim_struct);

            distortion_measure_l(l_iter) = result_leader.distortion_measure;
            utility_leader_l(l_iter) = result_leader.utility_leader;
            break
        else
            sim_struct.sim_setting.fixed_bandwidth_k = false;
            sim_struct.sim_setting.fixed_processing_freq_server_k = false;

            result_leader = leader_opt_problem_minmax_ps(lambda_k, sim_struct);
        end
        
        % Optional iteration printout
        if sim_struct.sim_setting.print_iter_result
            fprintf('(l = %d) T_total = %f;\n', l_iter, result_leader.T_opt);
        end
        rate_k = result_leader.rate_k;
    
        rate_k_over_l(:, l_iter) = result_leader.rate_k;
        bandwidth_k_over_l(:, l_iter) = result_leader.bandwidth_k;
        processing_freq_server_k_over_l(:, l_iter) = result_leader.processing_freq_server_k;
        T_total_over_l(l_iter) = result_leader.T_opt;
        
        distortion_measure_l(l_iter) = result_leader.distortion_measure;
        utility_leader_l(l_iter) = result_leader.utility_leader;

        if sim_struct.sim_setting.save_runtimes && isfield(result_leader, 'cvx_run_time')
            runtimes_over_l(l_iter) = result_leader.cvx_run_time;
        end
        
        %% Followers' best-responses and dual update
        beta_opt_func = @(x, k) compression_ratio_follower_single(x, k, sim_struct);
        mu_opt_func = @(x, k) mu_transmission_follower_single(x, rate_k(k), k, sim_struct);
        
        % Choose dual update method based on compression settings
        if sim_struct.sim_setting.allow_partial_compression
            % Use subset update for partial compression scenarios
            lambda_k_over_l(:, :, l_iter+1) = update_lambda_subset_followers(lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_struct, ...
                sim_struct.sim_env.compression_participants);
        else
            % Use full update for all sensors compressing
            lambda_k_over_l(:, :, l_iter+1) = update_lambda_all_followers(lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_struct);
        end
        
        lambda_k = lambda_k_over_l(:,:,l_iter+1);
        
        % Simple convergence check on T_total running values
        if l_iter >= 5
            if mean(abs(diff(T_total_over_l(l_iter-4:l_iter)))) <= sim_struct.sim_setting.stackelberg_conv_bound
                break
            end
        end
    end
    
    % ==== Output packaging (baseline vs full Stackelberg) ====
    if sim_struct.baseline_mode == "wc" || sim_struct.baseline_mode == "centr"
        res_out = struct( ...
            'distortion_measure', distortion_measure_l(l_iter), ... % Final distortion metric
            'utility_leader', utility_leader_l(l_iter), ... % Final utility
            'result_leader_last', result_leader, ... % Optimization details
            'T_opt', result_leader.T_opt ... % Final completion time
            );
        % Attach centralized SCA diagnostics if present
        if isfield(result_leader, 'last_iter')
            res_out.last_iter = result_leader.last_iter;
        else
            res_out.last_iter = NaN;
        end
        if isfield(result_leader, 'last_relchg')
            res_out.last_relchg = result_leader.last_relchg;
        else
            res_out.last_relchg = NaN;
        end
    else
        res_out = struct( ...
            'result_leader_last', result_leader, ... % Last leader solution
            'rate_k_over_l', rate_k_over_l(:, 1:l_iter), ... % Rates over iterations
            'lambda_k_over_l', lambda_k_over_l(:, :, 1:l_iter + 1), ... % Duals over iterations
            'bandwidth_k_over_l', bandwidth_k_over_l(:, 1:l_iter), ... % Bandwidths over iterations
            'processing_freq_server_k_over_l', processing_freq_server_k_over_l(:, 1:l_iter), ... % Server freqs over iterations
            'T_total_over_l', T_total_over_l(:, 1:l_iter), ... % Total time per iteration
            'utility_leader_over_l', utility_leader_l(:, 1:l_iter), ... % Objective per iteration
            'distortion_measure_over_l', distortion_measure_l(:, 1:l_iter), ... % Distortion per iteration
            'T_opt', T_total_over_l(l_iter), ... % Final total time
            'distortion_measure', distortion_measure_l(l_iter), ... % Final distortion
            'utility_leader', utility_leader_l(l_iter), ... % Final utility
            'num_iteration', l_iter ... % Iterations performed
            );
    end
    
    if sim_struct.sim_setting.save_runtimes && isfield(result_leader, 'cvx_run_time')        % Save CVX runtimes
        res_out.runtimes_over_l = runtimes_over_l(:, 1:l_iter);  % CVX runtimes over iterations
    end
    
end