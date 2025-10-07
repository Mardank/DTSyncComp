function result_leader = leader_opt_problem_minmax_bs3(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM_MINMAX_BS3 Baseline 3: fixed bandwidth and fixed processing
%   Implements leader evaluation with both bandwidth and processing fixed to
%   equal shares; only computes resulting metrics.
%
%   NOTE: This function was created using AI assistance.

    % ==== Sizes and aliases ====
    K = sim_struct.K;
    sim_param = sim_struct.sim_param;

    % === Followers' responses and compression time ===
    compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
    c_k = get_c_k(sim_struct);
    T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

    % Fixed equal shares
    bandwidth_k = ones(K, 1) * sim_param.B / K;
    processing_freq_server_k = ones(K, 1) * sim_param.C_DT / K;

    % Times from fixed allocations
    T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
    T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

    % Distortion
    distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
    distortion_measure = func_distortion_measure(distortion_k, sim_struct);

    % Rate (from fixed bandwidth)
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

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


