function res_out = stackelberg_algorithm(sim_struct)
%MU_TRANSMISSION_FOLLOWER Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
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

    rate_k_over_l = zeros(K, L);
    bandwidth_k_over_l = zeros(K, L);
    processing_freq_server_k_over_l = zeros(K, L);
    
    % Iterative 
    for l_iter = 1:L
        %% Leader optimization problem
        if sim_struct.baseline_mode == "bs1"
            sim_struct.sim_setting.fixed_bandwidth_k = false;
            sim_struct.sim_setting.fixed_processing_freq_server_k = true;

            result_leader = leader_opt_problem_minmax_base(lambda_k, sim_struct);
        elseif sim_struct.baseline_mode == "bs2"
            sim_struct.sim_setting.fixed_bandwidth_k = true;
            sim_struct.sim_setting.fixed_processing_freq_server_k = false;

            result_leader = leader_opt_problem_minmax_base(lambda_k, sim_struct);
        elseif sim_struct.baseline_mode == "bs3"
            sim_struct.sim_setting.fixed_bandwidth_k = true;
            sim_struct.sim_setting.fixed_processing_freq_server_k = true;
            
            result_leader = leader_opt_problem_minmax_base(lambda_k, sim_struct);
        elseif sim_struct.baseline_mode == "centr"
            result_leader = centralized_problem_minmax(sim_struct);

            distortion_measure_l(l_iter) = result_leader.distortion_measure;
            utility_leader_l(l_iter) = result_leader.utility_leader;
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

            result_leader = leader_opt_problem_minmax_base(lambda_k, sim_struct);
        end
        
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

        %% Subgradient update
        beta_opt_func = @(x, k) compression_ratio_follower_single(x, k, sim_struct);
        mu_opt_func = @(x, k) mu_transmission_follower_single(x, rate_k(k), k, sim_struct);
        
        lambda_k_over_l(:, :, l_iter+1) = update_lambda_all_followers(lambda_k, rate_k, beta_opt_func, mu_opt_func, sim_struct);
        
        lambda_k = lambda_k_over_l(:,:,l_iter+1);
        
        if l_iter >= 5
            if mean(abs(diff(T_total_over_l(l_iter-4:l_iter)))) <= sim_struct.sim_setting.stackelberg_conv_bound
                break
            end
        end
    end
    
    if sim_struct.baseline_mode == "wc" || sim_struct.baseline_mode == "centr"
        res_out = struct( ...
            'distortion_measure', distortion_measure_l(l_iter), ...
            'utility_leader', utility_leader_l(l_iter), ...
            'result_leader_last', result_leader, ...
            'T_opt', result_leader.T_opt ...
            );
    else
        res_out = struct( ...
            'result_leader_last', result_leader, ...
            'rate_k_over_l', rate_k_over_l(:, 1:l_iter), ...
            'lambda_k_over_l', lambda_k_over_l(:, :, 1:l_iter + 1), ...
            'bandwidth_k_over_l', bandwidth_k_over_l(:, 1:l_iter), ...
            'processing_freq_server_k_over_l', processing_freq_server_k_over_l(:, 1:l_iter), ...
            'T_total_over_l', T_total_over_l(:, 1:l_iter), ...
            'T_opt', T_total_over_l(l_iter), ...
            'distortion_measure', distortion_measure_l(l_iter), ...
            'utility_leader', utility_leader_l(l_iter), ...
            'num_iteration', l_iter ...
            );
    end
end