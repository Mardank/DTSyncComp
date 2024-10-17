function x_next = follower_gradient_update(L_func, grad_L, x_init, k, sim_struct)
%FOLLOWER_GRADIENT_ASCENT Summary of this function goes here
%   Detailed explanation goes here
    
    sim_setting = sim_struct.sim_setting;

    % t_step_tmp = 10;
    ls_result = line_search_lambda(L_func, x_init, sim_setting.t_step_min, grad_L);
    % t_step_tmp = min(ls_result, [700; 700]);
    t_step_tmp = ls_result;
        
    x_next = max(x_init + t_step_tmp .* grad_L(x_init), ones(2, 1)*sim_setting.epsilon);
end

