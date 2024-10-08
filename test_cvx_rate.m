close all
clear

K = 3;
% ratio = [2/3; 1/3; 3/5];

% lambda_test = [2e3; 3e1; 4e3];
% lambda_test = [1/3; 1/3; 1/3];
lambda_test = rand(K, 2) * 1e3;
% lambda_test = 1.0e+04 * [2.4105, 4.6743; 9.4933, 5.34345; 0.2810, 0.4756];

B_max = 5e4;

sim_param = get_param_struct();
sim_setting = get_setting_struct();
sim_env = get_env_struct(K, sim_param);
% sim_env.Data_k = sim_env.Data_k .* [1/3; 5/3; 3/4];

%% === Compression time ===
compression_ratio_k = compression_ratio_follower_vec(lambda_test, sim_env, sim_param);
% mu_transmission_k = mu_transmission_follower_vec(lambda_test, rate_k, sim_env, sim_param, sim_setting);

T_compression_k = sim_env.Data_k ./ sim_env.compression_freq_k ...
    .* func_compression_complexity(compression_ratio_k, sim_param);
T_total_compression = sum(T_compression_k);


%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_quiet true

    % cvx_precision high

	% === Optimization Variables ===
	variable bandwidth_k(K);
    variable rate_k(K);
    
    variable T_total_transmission;
    % variable T_transmission_k(K);
    
    c_k = sim_env.P_kmax .* pow_pos(abs(sim_env.H_k),2) / sim_param.N_0;

    % = Transmission time =
    % rate_tmp = (-1) * rel_entr(bandwidth_k, bandwidth_k + c_k);
    T_transmission_k = sqrt(lambda_test(:, 2) .* sim_env.Data_k) .* pow_p(rate_k, -1/2);

	% === Objective Function ===
	minimize(T_total_transmission)
    
	% === Optimization Constraints ===
	subject to
        T_total_transmission >= sum(T_transmission_k);

        % = Data transmission time = 
        % T_transmission_k >= pow_p(lambda_test .* rate_k, -1/2);
        % inv_pos(T_transmission_k) <= pow_p(lambda_test .* rate_k, 1/2);

		% C1 - Constraint bandwidth
		sum(bandwidth_k) <= B_max;
        
        % C3
        for k = 1:K
			(-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + c_k(k)) ./ log(2) ...
			>= rate_k(k);
        end
cvx_end


%% === Transmission time ===
cvx_begin 
    cvx_solver mosek
    cvx_quiet true

	% === Optimization Variables ===
    variable processing_freq_server_k(K);

    variable T_total_processing;
    variable T_processing_k(K);

    % = DT processing time = 
    % T_processing_k = sim_env.Data_k .* sim_env.complexity_k .* inv_pos(processing_freq_server_k);

	% === Objective Function ===
	minimize(T_total_processing)

	% === Optimization Constraints ===
	subject to
        T_total_processing >= sum(T_processing_k);

		% C2 - Constraint processing frequency
		sum(processing_freq_server_k) <= sim_param.C_DT;

        % = DT processing time = 
        pow_p(T_processing_k, -1) <= processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k);
cvx_end


% rate_k = zeros(K, 1);
% 
% for k = 1:K
%     rate_k(k) = (-1) * rel_entr(bandwidth_k(k), bandwidth_k(k) + ratio(k))./ log(2);
% end

% bandwidth_var = sym('x', [K 1]);
% rate_func = (-1) * bandwidth_var .* log(bandwidth_var ./(bandwidth_var +  c_k));
% T_transmission_k_func = 1./sqrt(rate_func);
% 
% fplot(T_transmission_k_func, [0, B_max])
% hold on
% for k = 1:K
%     test_tmp(bandwidth_var(k)) = T_transmission_k_func(k);
%     plot(bandwidth_k(k), double(test_tmp(bandwidth_k(k))), 'or');
% end

% rate_func = @(b) ((-1) * rel_entr(b, b + c_k))./ log(2);
% 
% fprintf('Values rate_k >= -rel_entr(b,b+c): %d >= %d\n', ...
%     sum(rate_k), sum(rate_func(bandwidth_k)));
% 
% fprintf('Values sum(bandwidth_k) <= B_max: %d <= %d\n', sum(bandwidth_k), B_max);

% fprintf('Values sum(processing_freq_server_k) <= C_{DT}: %d <= %d\n', ...
%    sum(processing_freq_server_k), sim_param.C_DT);
% 
% fprintf('Values sum(pow_p(T_processing_k, -1)) >= sum(processing_freq_server_k./c): %d >= %d\n', ...
%     sum(pow_p(T_processing_k, -1)), sum(processing_freq_server_k ./ (sim_env.Data_k .* sim_env.complexity_k)));

% [c_k, c_k/sum(c_k), rate_k/sum(rate_k)]

fprintf('T_comp = %d;\n', T_total_compression);
fprintf('T_trans = %d;\n', T_total_transmission);
fprintf('T_DT = %d;\n', T_total_processing);
fprintf('T_total = %d;\n', T_total_compression + T_total_transmission + T_total_processing);