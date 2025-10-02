function result_leader = centralized_problem_minmax(sim_struct)
%CENTRALIZED_PROBLEM Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

K = sim_struct.K;

max_it   = 30;
tol_rel  = 1e-9;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

% Init beta^(0) feasibly (e.g., mid of [1, beta_max])
compression_ratio_k_iter = 0.5*(1 + sim_env.compression_ratio_max_k(:));

for it = 1:max_it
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
    
		    % C3 - Constraint processing frequency
		    sum(processing_freq_server_k) <= sim_param.C_DT;
    
		    % C4 - Total time 
		    (T_compression_k + T_transmission_k + T_processing_k) <= T_total;
		    
		    % C5a - Compression time
		    % exp(compression_ratio_k .* sim_param.compression_alg_const) <= (T_compression_k .* sim_env.compression_freq_k + exp(sim_param.compression_alg_const)) ./ sim_env.Data_k;
            for k = 1:K
                % Constraint y > 0, y*exp(x/y) <= z as {x,y,z} == exponential(1)
                {compression_ratio_k(k) .* sim_param.compression_alg_const, 1, ...
                    (T_compression_k(k) .* sim_env.compression_freq_k(k)) ...
                     ./ sim_env.Data_k(k) + exp(sim_param.compression_alg_const)} == exponential(1);
            end
    
		    % C5b - Transmission time
		    for k = 1:K
			    (-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			    >= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
            end
    
		    % C5c - Processing time
            % const_C5c = 1e2;
		    % (sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k)) / const_C5c ...
            %     <= T_processing_k / const_C5c;
		    (processing_freq_server_k)  ...
                >= (sim_env.Data_k .* sim_env.complexity_k) .* inv_pos(T_processing_k);
    
            % C6 - Distortion
            g_k_iter = 2.^(2*data_symbol_size_k .* (1./compression_ratio_k_iter - 1));
            g_k_diff_iter = -2*data_symbol_size_k*log(2)./compression_ratio_k_iter.^2 .* g_k_iter;
        
            D_max >= (1 - (g_k_iter + g_k_diff_iter .* (compression_ratio_k - compression_ratio_k_iter))) .* sim_env.std_source_k(k)^2
                
            % for k = 1:K
            %     2*data_symbol_size_k(k) * (inv_pos(compression_ratio_k(k)) - 1) ...
            %         <= log(1 - D_max./sim_env.std_source_k(k)^2)/log(2)
            % end
    cvx_end

    if cvx_status ~= "Solved"
        fprintf('CVX status is "%s"\n', cvx_status)
    end
    
    % --- check convergence on beta ---
    compression_ratio_k_iter_new = compression_ratio_k;
    relchg   = norm(compression_ratio_k_iter_new - compression_ratio_k_iter) / max(1e-9, norm(compression_ratio_k_iter));
    % optional damping to improve stability:
    % beta_new = 0.7*beta_prev + 0.3*beta_new;

    if relchg < tol_rel
        fprintf('SCA converged at iter %d (rel change %.2e)\n', it, relchg);
        compression_ratio_k_iter = compression_ratio_k_iter_new;
        break;
    end
    compression_ratio_k_iter = compression_ratio_k_iter_new;
end 

if cvx_status ~= "Solved"
    fprintf('CVX status is "%s"\n', cvx_status)
end

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

T_out = max(T_compression_k + T_transmission_k + T_processing_k);
distortion_k = get_distortion_rate_func(compression_ratio_k, sim_struct);
distortion_measure = func_distortion_measure(distortion_k, sim_struct);

utility_leader= T_out + sim_param.scaling_time_distortion*distortion_measure;

result_leader = struct( ...
    'bandwidth_k', bandwidth_k, ...
    'rate_k', (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2), ...
    'compression_ratio_k', compression_ratio_k, ...
    'processing_freq_server_k', processing_freq_server_k, ...
    'T_compression_k', T_compression_k, ...
    'T_transmission_k', T_transmission_k, ...
    'T_processing_k', T_processing_k, ...
    'T_opt', T_out, ...
    'cvx_status', cvx_status, ...
    'distortion_measure', distortion_measure, ...
    'utility_leader', utility_leader ...
    );
end

