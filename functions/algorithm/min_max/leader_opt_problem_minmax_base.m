function result_leader = leader_opt_problem_minmax_base(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM_MINMAX_BASE Solve leader's optimization problem in Stackelberg game
%   This function solves the leader's optimization problem in the Stackelberg
%   game framework. It optimizes bandwidth allocation and processing frequency
%   allocation while considering the followers' optimal responses based on
%   dual variables from the Lagrange optimization.
%
%   INPUT:
%   -> lambda_k - Dual variables for all users (Kx2 matrix)
%   -> sim_struct - Simulation structure containing:
%                   K: Number of users
%                   sim_env: Environment parameters
%                   sim_param: System parameters
%                   sim_setting: Simulation settings
%
%   OUTPUT:
%   -> result_leader - Structure containing optimization results:
%                      rate_k: Optimal communication rates (Kx1)
%                      bandwidth_k: Optimal bandwidth allocation (Kx1)
%                      processing_freq_server_k: Optimal processing frequencies (Kx1)
%                      compression_ratio_k: Optimal compression ratios (Kx1)
%                      T_compression_k: Compression times (Kx1)
%                      T_transmission_k: Transmission times (Kx1)
%                      T_processing_k: Processing times (Kx1)
%                      T_opt: Optimal total completion time (scalar)
%                      distortion_measure: System distortion measure (scalar)
%                      utility_leader: Leader's utility value (scalar)
%
%   ALGORITHM:
%   1. Calculate followers' optimal compression ratios
%   2. Handle fixed resource allocation if specified
%   3. Solve convex optimization for bandwidth and processing frequency
%   4. Calculate final performance metrics
%
%   NOTE: This implements the leader's optimization in the Stackelberg game
%   with consideration of followers' optimal responses.
%
%   NOTE: This documentation was enhanced using AI assistance.

% ==== Problem size and aliases ====
K = sim_struct.K;

% ==== Unpack environment and parameters ====
sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Followers' responses and compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_env, sim_struct);

% Precompute SNR-related constant for rate expression
c_k = get_c_k(sim_struct);

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

% Optional: fixed processing frequencies
if sim_struct.sim_setting.fixed_processing_freq_server_k
    processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;
    T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);
end

% Optional: fixed bandwidth shares
if sim_struct.sim_setting.fixed_bandwidth_k
	bandwidth_k = ones(K, 1) * sim_param.B/K;
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
    T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
end 

distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
distortion_measure = func_distortion_measure(distortion_k, sim_struct);

%% === Leader optimization for bandwidth and processing ===
cvx_begin 
    cvx_solver mosek
    cvx_precision medium
    cvx_quiet true

    % === Optimization Variables ===
    if not(sim_struct.sim_setting.fixed_bandwidth_k)
	    variable bandwidth_k(K);
        variable T_transmission_k(K);
        
        rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
    end 

    if not(sim_struct.sim_setting.fixed_processing_freq_server_k)
        variable processing_freq_server_k(K);
        variable T_processing_k(K);

        rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
    end

    % variable T_transmission_k(K);
    variable T_total

    % === Objective Function ===
	minimize(T_total + sim_param.scaling_time_distortion * distortion_measure)

    % === Optimization Constraints ===
	subject to
        T_total >= T_compression_k + T_transmission_k + T_processing_k;
        
		% C1 - Constraint bandwidth
        if not(sim_struct.sim_setting.fixed_bandwidth_k)
		    sum(bandwidth_k) <= sim_param.B;
            
        end
        
		% C2 - Constraint processing frequency
        if not(sim_struct.sim_setting.fixed_processing_freq_server_k)
		    sum(processing_freq_server_k) <= sim_param.C_DT;
        end
        
        % = Transmission time =
        if not(sim_struct.sim_setting.fixed_bandwidth_k) && sim_struct.sim_setting.fixed_processing_freq_server_k
            % T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
            for k = 1:K
			    rate_k >= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), rate_k(k)]);
            end
        elseif not(sim_struct.sim_setting.fixed_bandwidth_k) && not(sim_struct.sim_setting.fixed_processing_freq_server_k)
            T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
        end 

        if not(sim_struct.sim_setting.fixed_processing_freq_server_k)
            % = DT processing time = reciprocal cone linking time and frequency
            pow_p(T_processing_k, -1) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
        end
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
    'compression_ratio_k', compression_ratio_k, ... % Optimal compression ratio per user
    'T_compression_k', T_compression_k, ... % Compression time per user [s]
    'T_transmission_k', T_transmission_k, ... % Transmission time per user [s]
    'T_processing_k', T_processing_k, ... % Processing time per user [s]
    'T_opt', T_out, ... % Optimal completion time (max over users) [s]
    'distortion_measure', distortion_measure, ... % Aggregate distortion metric
    'utility_leader', utility_leader ... % Objective value (time + weighted distortion)
    );
end

