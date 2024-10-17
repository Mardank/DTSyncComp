function result_follower = follower_gradient_ascent(L_func, grad_L, x_init, k, sim_struct)
%FOLLOWER_GRADIENT_ASCENT Summary of this function goes here
%   Detailed explanation goes here

    sim_setting = sim_struct.sim_setting;

    I = sim_setting.follower_iteration_max;
    
    x_over_i = ones(2, I+1);
    x_over_i(:, 1) = x_init;
    x_current = x_init;
    
    for i = 1:I
        t_step_tmp = line_search_lambda(L_func, x_current, sim_setting.t_step_min, grad_L);
        
        x_current = max(double(x_current + t_step_tmp .* grad_L(x_current)), ones(2, 1)*sim_setting.epsilon);
        x_over_i(:, i+1) = x_current;
    
        if abs(x_current - x_over_i(:,i)) <= sim_setting.gradient_conv_bound
            break
        end
    end

    result_follower = struct( ...
        'x_over_i', x_over_i(:, 1:i+1), ...
        'x_opt', x_current);
end

