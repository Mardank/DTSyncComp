function result_leader = leader_opt_problem_minmax_bs1(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM_MINMAX_BS1 Baseline 1: fixed processing, free bandwidth
%   Implements leader optimization with fixed processing frequencies and
%   optimized bandwidth allocation.
%
%   NOTE: This function was created using AI assistance.

% ==== Sizes and aliases ====
K = sim_struct.K;

% ==== Unpack environment and parameters ====
sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

% === Followers' responses and compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_env, sim_struct);

% Precompute SNR-related constant for rate expression
c_k = get_c_k(sim_struct);
T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

% Fixed processing frequencies
processing_freq_server_k = ones(K, 1) * sim_param.C_DT / K;
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

% Distortion term
distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
distortion_measure = func_distortion_measure(distortion_k, sim_struct);

% === Optimize bandwidth only ===
cvx_begin
    cvx_solver mosek
    cvx_precision medium %?
    cvx_quiet true

    variable bandwidth_k(K)
    variable T_transmission_k(K)
    variable T_total

    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

    minimize(T_total + sim_param.scaling_time_distortion * distortion_measure)
    subject to
        T_total >= T_compression_k + T_transmission_k + T_processing_k;

        % Sum bandwidth constraint
        sum(bandwidth_k) <= sim_param.B;

        % Transmission time link (fixed processing case)
        % T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
        T_transmission_k >= sim_env.Data_k .* inv_pos(rate_k .* compression_ratio_k);
cvx_end

if cvx_status ~= "Solved"
    fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
end

% Recompute with optimal bandwidth
rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);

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


