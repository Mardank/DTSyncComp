function result_leader = leader_opt_problem_minmax_wc(compression_ratio_fixed, sim_struct)
%LEADER_OPT_PROBLEM_MINMAX_WC Solve leader's optimization with worst-case compression
%   This function solves the leader's optimization problem in the Stackelberg
%   game framework with fixed compression ratios (worst-case scenario).
%   It optimizes bandwidth allocation and processing frequency allocation
%   while considering the impact of fixed compression ratios on system performance.
%
%   INPUT:
%   -> compression_ratio_fixed - Fixed compression ratios for all users (Kx1 vector)
%   -> sim_struct - Simulation structure containing:
%                   K: Number of users
%                   sim_env: Environment parameters
%                   sim_param: System parameters
%
%   OUTPUT:
%   -> result_leader - Structure containing optimization results:
%                      rate_k: Optimal communication rates (Kx1)
%                      bandwidth_k: Optimal bandwidth allocation (Kx1)
%                      processing_freq_server_k: Optimal processing frequencies (Kx1)
%                      compression_ratio_k: Fixed compression ratios (Kx1)
%                      T_compression_k: Compression times (Kx1)
%                      T_transmission_k: Transmission times (Kx1)
%                      T_processing_k: Processing times (Kx1)
%                      T_opt: Optimal total completion time (scalar)
%                      distortion_measure: System distortion measure (scalar)
%                      utility_leader: Leader's utility value (scalar)
%
%   ALGORITHM:
%   1. Use fixed compression ratios (worst-case scenario)
%   2. Calculate compression times based on fixed ratios
%   3. Solve convex optimization for bandwidth and processing frequency
%   4. Calculate final performance metrics
%
%   NOTE: This implements the worst-case scenario where compression ratios
%   are fixed and cannot be optimized by the followers.
%
%   NOTE: This documentation was enhanced using AI assistance.

% ==== Problem size and aliases ====
K = sim_struct.K;

% ==== Unpack environment and parameters ====
sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Fixed compression ratios and times ===
compression_ratio_k = compression_ratio_fixed;

T_compression_k = sim_env.Data_k ./ sim_env.compression_freq_k ...
    .* func_compression_complexity(compression_ratio_k, sim_struct);

distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
distortion_measure = func_distortion_measure(distortion_k, sim_struct);

%% === Leader optimization for bandwidth and processing ===
cvx_begin 
    cvx_solver mosek
    cvx_precision medium
    cvx_quiet true

    % === Optimization Variables ===
	variable bandwidth_k(K);
	% bandwidth_k = ones(K, 1) * sim_param.B/K;

    variable processing_freq_server_k(K);
	% processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;
    % variable rate_k(K) nonnegative

    variable T_transmission_k(K);
    variable T_processing_k(K);

    % T_processing_k = (sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k));

    variable T_total
    
    c_k = get_c_k(sim_struct);

    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

    % === Objective Function ===
	minimize(T_total + sim_param.scaling_time_distortion*distortion_measure)

    % === Optimization Constraints ===
	subject to
        T_total >= T_compression_k + T_transmission_k + T_processing_k;

		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= sim_param.B;
	    
		% C2 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

        % C3 - Communication rate
        % for k = 1:K
		% 	(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
		% 	>= rate_k(k);
        % end
        % (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2) >= rate_k

        % = Transmission time =
        T_transmission_k >= sim_env.Data_k .* inv_pos(rate_k);

        % = DT processing time = 
        pow_p(T_processing_k, -1) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
        
cvx_end

% ==== Diagnostics ====
if cvx_status ~= "Solved"
    fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
end

% Recompute rates with optimal bandwidth
rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

% Aggregate metrics and utility
T_out = max(T_compression_k + T_transmission_k + T_processing_k);
utility_leader= T_out + sim_param.scaling_time_distortion*distortion_measure;

result_leader = struct( ...
    'rate_k', rate_k, ... % Achieved rates per user [bit/s]
    'bandwidth_k', bandwidth_k, ... % Optimal bandwidth per user [Hz]
    'processing_freq_server_k', processing_freq_server_k, ... % Server processing frequency per user [cycles/s]
    'compression_ratio_k', compression_ratio_k, ... % Fixed compression ratio per user
    'T_compression_k', T_compression_k, ... % Compression time per user [s]
    'T_transmission_k', T_transmission_k, ... % Transmission time per user [s]
    'T_processing_k', T_processing_k, ... % Processing time per user [s]
    'T_opt', T_out, ... % Optimal completion time (max over users) [s]
    'distortion_measure', distortion_measure, ... % Aggregate distortion metric
    'utility_leader', utility_leader ... % Objective value (time + weighted distortion)
    );
end

