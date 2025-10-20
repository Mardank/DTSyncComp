function result_leader = leader_opt_problem_minmax_ps(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM_MINMAX_PS Proposed scheme: no parameter is fixed
%   Directly solves the leader's problem with both bandwidth and processing
%   optimized (no fixed parameters), considering followers' compression.
%
%   INPUT:
%   -> lambda_k   - Dual variables for all users (Kx2)
%   -> sim_struct - Simulation structure

    % ==== Sizes and aliases ====
    K = sim_struct.K;
    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;

    % === Followers' responses and compression time ===
    compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
    c_k = get_c_k(sim_struct);
    T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

    % Distortion term
    distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
    distortion_measure = func_distortion_measure(distortion_k, sim_struct);

    if sim_struct.sim_setting.save_runtimes
        % cvx_begin; cvx_end;
        cvx_tic;
    end
    % === Optimize bandwidth and processing ===
    cvx_begin
        cvx_solver mosek
        cvx_precision medium
        cvx_quiet true

        variable bandwidth_k(K)
        variable processing_freq_server_k(K)
        variable T_transmission_k(K)
        variable T_processing_k(K)
        
        variable T_total

        rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

        minimize(T_total + sim_param.scaling_time_distortion * distortion_measure)
        subject to
            % Resource budgets
            sum(bandwidth_k) <= sim_param.B;
            sum(processing_freq_server_k) <= sim_param.C_DT;

            % Total time per user
            T_total >= T_compression_k + T_transmission_k + T_processing_k;

            % Transmission time link (both resources free)
		    for k = 1:K
			    (-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			    >= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
            end

            % Processing time reciprocal cone
		    (processing_freq_server_k)  ...
                >= (sim_env.Data_k .* sim_env.complexity_k) .* inv_pos(T_processing_k);
    
    cvx_end

    if sim_struct.sim_setting.save_runtimes
        run_time = cvx_toc;
        cvx_run_time = sum(run_time(3:5));
    end

    % Diagnostics
    if cvx_status ~= "Solved"
        fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
    end

    % Recompute with optimal allocations
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
    T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
    T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

    % Aggregate
    T_out = max(T_compression_k + T_transmission_k + T_processing_k);
    utility_leader = T_out + sim_param.scaling_time_distortion * distortion_measure;

    result_leader = struct( ...
        'rate_k', rate_k, ...
        'bandwidth_k', bandwidth_k, ...
        'processing_freq_server_k', processing_freq_server_k, ...
        'compression_ratio_k', compression_ratio_k, ...
        'T_compression_k', T_compression_k, ...
        'T_transmission_k', T_transmission_k, ...
        'T_processing_k', T_processing_k, ...
        'T_opt', T_out, ...
        'distortion_measure', distortion_measure, ...
        'utility_leader', utility_leader ...
    );

    if sim_struct.sim_setting.save_runtimes
        result_leader.cvx_run_time = cvx_run_time;
    end
end


