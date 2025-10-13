function result_leader = leader_opt_problem_minmax_bs2(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM_MINMAX_BS2 Baseline 2: fixed bandwidth, free processing
%   Implements leader optimization with fixed equal bandwidth sharing and
%   optimized processing frequencies.
%
%   NOTE: This function was created using AI assistance.

    % ==== Sizes and aliases ====
    K = sim_struct.K;
    sim_env = sim_struct.sim_env;
    sim_param = sim_struct.sim_param;

    % === Followers' responses and compression time ===
    compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
    c_k = get_c_k(sim_struct);
    T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

    % Fixed bandwidth shares
    bandwidth_k = ones(K, 1) * sim_param.B / K;
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
    T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);

    % Distortion term
    distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
    distortion_measure = func_distortion_measure(distortion_k, sim_struct);

    % === Optimize processing only ===
    cvx_begin
        cvx_solver mosek
        cvx_precision medium
        cvx_quiet true

        variable processing_freq_server_k(K) nonnegative
        variable T_processing_k(K) nonnegative
        variable T_total nonnegative

        minimize(T_total + sim_param.scaling_time_distortion * distortion_measure)
        subject to
            T_total >= T_compression_k + T_transmission_k + T_processing_k;

            % Sum processing constraint
            sum(processing_freq_server_k) <= sim_param.C_DT;

            % Processing time reciprocal cone
            inv_pos(T_processing_k) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
    cvx_end

    if cvx_status ~= "Solved"
        fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
    end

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
end


