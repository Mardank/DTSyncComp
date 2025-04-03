function result_leader = leader_opt_problem_minmax_base(lambda_k, sim_struct)
%LEADER_OPT_PROBLEM Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

K = sim_struct.K;

sim_env = sim_struct.sim_env;
sim_param = sim_struct.sim_param;

%% === Compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_k, sim_struct);
% mu_transmission_k = mu_transmission_follower_vec(lambda_k, rate_k, sim_env, sim_struct);

c_k = get_c_k(sim_struct);

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);

if sim_struct.sim_setting.fixed_processing_freq_server_k
    processing_freq_server_k = ones(K, 1) * sim_param.C_DT/K;
    T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);
end

if sim_struct.sim_setting.fixed_bandwidth_k
	bandwidth_k = ones(K, 1) * sim_param.B/K;
    rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);
    T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
end 

rate_compratio_k = get_rate_compressionratio(compression_ratio_k, sim_struct);
distortion_k = get_distortion_rate_func(rate_compratio_k, sim_struct);
distortion_measure = func_distortion_measure(distortion_k, sim_struct);

%% === Transmission time ===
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
			    rate_k >= sim_env.Data_k(k) .* prod_inv([T_transmission_k(k), compression_ratio_k(k)]);
            end
        elseif not(sim_struct.sim_setting.fixed_bandwidth_k) && not(sim_struct.sim_setting.fixed_processing_freq_server_k)
            T_transmission_k >= sqrt(lambda_k(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);
        end 

        if not(sim_struct.sim_setting.fixed_processing_freq_server_k)
            % = DT processing time = 
            pow_p(T_processing_k, -1) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
        end
cvx_end

if cvx_status ~= "Solved"
    fprintf('\t\t\tCVX status is not "%s"\n', cvx_status)
end

rate_k = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k) ./ log(2);

T_compression_k = func_T_compression(compression_ratio_k, sim_struct);
T_transmission_k = func_T_transmission(compression_ratio_k, bandwidth_k, sim_struct);
T_processing_k = func_T_processing(processing_freq_server_k, sim_struct);

T_out = max(T_compression_k + T_transmission_k + T_processing_k);
utility_leader= T_out +  + sim_param.scaling_time_distortion*distortion_measure;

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

