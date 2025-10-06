function x_next = follower_gradient_update(L_func, grad_L, x_init, sim_struct)
%FOLLOWER_GRADIENT_UPDATE Perform gradient ascent update with line search
%   This function performs one iteration of gradient ascent optimization
%   for the follower's Lagrange function. It uses line search to determine
%   the optimal step size and ensures the solution remains feasible.
%
%   INPUT:
%   -> L_func - Callable Lagrange function to be maximized (function handle)
%   -> grad_L - Callable gradient function (function handle)
%   -> x_init - Initial point for optimization (2x1 vector)
%   -> sim_struct - Simulation structure containing:
%                   sim_setting.t_step_min: Minimum step size
%                   sim_setting.epsilon: Minimum feasible value
%
%   OUTPUT:
%   -> x_next - Next estimate of the optimal point (2x1 vector)
%
%   ALGORITHM:
%   1. Use line search to find optimal step size
%   2. Update position: x_next = x_init + t_step * grad_L(x_init)
%   3. Ensure feasibility: x_next >= epsilon
%
%   NOTE: This implements the gradient ascent step in the follower's
%   optimization problem within the Stackelberg game framework.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    sim_setting = sim_struct.sim_setting;

    % Use line search to determine optimal step size
    ls_result = line_search_lambda(L_func, x_init, sim_setting.t_step_min, grad_L);

    % Use the line search result as step size
    t_step_tmp = ls_result;
    
    % Perform gradient ascent update with feasibility constraint
    % x_next = max(x_init + t_step * grad_L(x_init), epsilon)
    x_next = max(x_init + t_step_tmp .* grad_L(x_init), ones(size(x_init))*sim_setting.epsilon);
end

