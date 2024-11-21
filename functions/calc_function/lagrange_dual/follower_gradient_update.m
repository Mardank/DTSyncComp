function x_next = follower_gradient_update(L_func, grad_L, x_init, sim_struct)
%FOLLOWER_GRADIENT_UPDATE Perform a gradient update using line-search
%   INPUT:
%   -> L_func = callable Lagrange function which should be maximized
%   -> grad_L = callable gradient function
%   -> x_init = the initial input
%   -> sim_struct = struct containing the simulation parameters
%
%	OUTPUT:
%   -> x_next = the next estimate of x
    
    sim_setting = sim_struct.sim_setting;

    % Get the step-size by using line-search
    ls_result = line_search_lambda(L_func, x_init, sim_setting.t_step_min, grad_L);

    % t_step_tmp = 10;
    % t_step_tmp = min(ls_result, [10; 10]);
    t_step_tmp = ls_result;
    
    % Calculate the next step in the gradient ascent search
    % -> should be larger than zero (constant epsilon)
    x_next = max(x_init + t_step_tmp .* grad_L(x_init), ones(size(x_init))*sim_setting.epsilon);
end

