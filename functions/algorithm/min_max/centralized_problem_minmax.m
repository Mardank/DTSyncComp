function result_leader = centralized_problem_minmax(sim_struct)
%CENTRALIZED_PROBLEM_MINMAX Solve centralized min-max optimization problem
%   This function solves the centralized optimization problem using a
%   min-max approach with distortion constraints. It uses CVX with MOSEK
%   solver to find the optimal resource allocation that minimizes total
%   completion time while satisfying distortion constraints.
%
%   INPUT:
%   -> sim_struct - Simulation structure containing:
%                   K: Number of users
%                   sim_env: Environment parameters
%                   sim_param: System parameters
%
%   OUTPUT:
%   -> result_leader - Structure containing optimization results:
%                      bandwidth_k: Optimal bandwidth allocation (Kx1)
%                      rate_k: Optimal communication rates (Kx1)
%                      compression_ratio_k: Optimal compression ratios (Kx1)
%                      processing_freq_server_k: Optimal processing frequencies (Kx1)
%                      T_compression_k: Compression times (Kx1)
%                      T_transmission_k: Transmission times (Kx1)
%                      T_processing_k: Processing times (Kx1)
%                      T_opt: Optimal total completion time (scalar)
%                      cvx_status: CVX solver status
%                      distortion_measure: System distortion measure (scalar)
%                      utility_leader: Leader's utility value (scalar)
%
%   ALGORITHM:
%   1. Initialize compression ratios
%   2. Iteratively solve convex optimization problem
%   3. Update compression ratios using SCA (Successive Convex Approximation)
%   4. Check convergence and repeat until satisfied
%
%   NOTE: This implements the centralized benchmark solution for comparison
%   with the distributed Stackelberg game approach.
%
%   NOTE: This documentation was enhanced using AI assistance.

% ==== Problem size and convenience aliases ====
K = sim_struct.K;

% ==== SCA outer-loop settings ====
max_it   = 30;        % maximum SCA iterations
tol_rel  = 1e-7;      % relative change tolerance on compression ratios

% ==== Unpack environment and parameters ====
sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

% ==== Initialization: feasible starting point for compression ratio ====
% Midpoint between 1 and the per-user maximum to ensure feasibility.
compression_ratio_k_iter = 0.5*(1 + sim_env.compression_ratio_max_k(:));

% If partial compression is enabled, fix non-participating sensors to no compression (beta=1)
use_partial_compression = isfield(sim_struct, 'sim_setting') && ...
    isfield(sim_struct.sim_setting, 'allow_partial_compression') && ...
    sim_struct.sim_setting.allow_partial_compression && ...
    isfield(sim_env, 'compression_participants');
if use_partial_compression
    idx_no_comp = ~sim_env.compression_participants(:);
    compression_ratio_k_iter(idx_no_comp) = 1;
end

converged_sca = false;
last_relchg = NaN;
last_iter = 0;

if sim_struct.sim_setting.save_runtimes
    total_runtime = 0;
end

for it = 1:max_it
    if sim_struct.sim_setting.save_runtimes
        % cvx_begin quiet; cvx_end;
        cvx_tic;
    end

    % ==== Inner CVX optimization (given current compression ratio linearization) ====
    cvx_begin
	    cvx_solver mosek
	    cvx_precision medium
	    cvx_quiet true
    
    %% === Optimization Variables ===
	    variable bandwidth_k(K) nonnegative;
        variable rate_k(K);
	    variable compression_ratio_k(K);
	    variable processing_freq_server_k(K) nonnegative;
    
	    variable T_total nonnegative;
	    variable T_compression_k(K);
	    variable T_transmission_k(K);
	    variable T_processing_k(K);
    
	    variable D_max nonnegative;
	    
        c_k = get_c_k(sim_struct);
        data_symbol_size_k = ceil(calc_entropy_gaussian(sim_env.std_source_k));
    
    %% === Objective Function ===
	    minimize(T_total + sim_param.scaling_time_distortion*D_max)
    
    %% === Optimization Constraints ===
    subject to
		    % C1 - Constraint bandwidth
		    sum(bandwidth_k) <= sim_param.B;
    
            % C2 - Maximum and Minimum compression ratio
            1 <= compression_ratio_k <= sim_env.compression_ratio_max_k;
            
            % If partial compression is enabled, enforce beta_k == 1 for non-participants
            if use_partial_compression
                for k = 1:K
                    if ~sim_env.compression_participants(k)
                        compression_ratio_k(k) == 1;
                    end
                end
            end
    
		    % C3 - Constraint processing frequency
		    sum(processing_freq_server_k) <= sim_param.C_DT;
    
		    % C4 - Total time 
		    (T_compression_k + T_transmission_k + T_processing_k) <= T_total;
		    
            % C5a - Compression time (exponential cone)
		    % exp(compression_ratio_k .* sim_param.compression_alg_const) <= (T_compression_k .* sim_env.compression_freq_k + exp(sim_param.compression_alg_const)) ./ sim_env.Data_k;
            for k = 1:K
                % Constraint y > 0, y*exp(x/y) <= z as {x,y,z} == exponential(1)
                {compression_ratio_k(k) .* sim_param.compression_alg_const, 1, ...
                    (T_compression_k(k) .* sim_env.compression_freq_k(k)) ...
                     ./ sim_env.Data_k(k) + exp(sim_param.compression_alg_const)} == exponential(1);
            end
    
            % C5b - Transmission time (rate lower bound via rel_entr)
		    for k = 1:K
			    (-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			    >= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
            end
    
            % C5c - Processing time (reciprocal constraint via convex cone)
            % const_C5c = 1e2;
		    % (sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k)) / const_C5c ...
            %     <= T_processing_k / const_C5c;
		    (processing_freq_server_k)  ...
                >= (sim_env.Data_k .* sim_env.complexity_k) .* inv_pos(T_processing_k);
    
            % C6 - Distortion (first-order SCA linearization)
            g_k_iter = 2.^(2*data_symbol_size_k .* (1./compression_ratio_k_iter - 1));
            g_k_diff_iter = -2*data_symbol_size_k*log(2)./compression_ratio_k_iter.^2 .* g_k_iter;
        
            D_max >= (1 - (g_k_iter + g_k_diff_iter .* (compression_ratio_k - compression_ratio_k_iter))) .* sim_env.std_source_k(k)^2
                
            % for k = 1:K
            %     2*data_symbol_size_k(k) * (inv_pos(compression_ratio_k(k)) - 1) ...
            %         <= log(1 - D_max./sim_env.std_source_k(k)^2)/log(2)
            % end
    cvx_end

    if sim_struct.sim_setting.save_runtimes
        run_time = cvx_toc;
        cvx_run_time = sum(run_time(3:5));
        total_runtime = total_runtime + cvx_run_time;
    end

    % ==== Diagnostics on solver status ====
    if cvx_status ~= "Solved"
        fprintf('CVX status is "%s"\n', cvx_status)
    end
    
    % ==== SCA update and convergence check ====
    compression_ratio_k_iter_new = compression_ratio_k;
    relchg   = norm(compression_ratio_k_iter_new - compression_ratio_k_iter) / max(1e-9, norm(compression_ratio_k_iter));
    % optional damping to improve stability:
    % beta_new = 0.7*beta_prev + 0.3*beta_new;

    if relchg < tol_rel
        compression_ratio_k_iter = compression_ratio_k_iter_new;
        converged_sca = true;
        last_relchg = relchg;
        last_iter = it;
        break;
    end
    compression_ratio_k_iter = compression_ratio_k_iter_new;  % iterate
    last_relchg = relchg;
    last_iter = it;
end 

% ==== Final diagnostics and post-processing ====
if converged_sca
    fprintf('\t\tSCA converged at iter %d (rel change %.2e)\n', last_iter, last_relchg);
else
    fprintf('\t\tSCA finished max iterations (%d) (final rel change %.2e)\n', last_iter, last_relchg);
end
if cvx_status ~= "Solved"
    fprintf('\t\tCVX status is "%s"\n', cvx_status)
end

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

% Aggregate metrics
T_out = max(T_compression_k + T_transmission_k + T_processing_k);  % completion time
distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);  % per-user distortions
distortion_measure = func_distortion_measure(distortion_k, sim_struct);    % scalar distortion metric

% Leader utility: weighted sum of time and distortion
utility_leader= T_out + sim_param.scaling_time_distortion*distortion_measure;

result_leader = struct( ...
    'bandwidth_k', bandwidth_k, ... % Optimal bandwidth per user [Hz]
    'rate_k', (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2), ... % Achieved rates per user [bit/s]
    'compression_ratio_k', compression_ratio_k, ... % Optimal compression ratio per user
    'processing_freq_server_k', processing_freq_server_k, ... % Server processing frequency per user [cycles/s]
    'T_compression_k', T_compression_k, ... % Compression time per user [s]
    'T_transmission_k', T_transmission_k, ... % Transmission time per user [s]
    'T_processing_k', T_processing_k, ... % Processing time per user [s]
    'T_opt', T_out, ... % Optimal completion time (max over users) [s]
    'cvx_status', cvx_status, ... % CVX solve status string
    'distortion_measure', distortion_measure, ... % Aggregate distortion metric
    'utility_leader', utility_leader, ... % Objective value (time + weighted distortion)
    'last_iter', last_iter, ... % SCA iterations executed
    'last_relchg', last_relchg ... % Final relative change used for convergence check
);

if sim_struct.sim_setting.save_runtimes
    result_leader.cvx_run_time = total_runtime;
end
end

