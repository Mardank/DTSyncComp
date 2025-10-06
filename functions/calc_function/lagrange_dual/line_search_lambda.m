function t_out = line_search_lambda(f, x_0, t_init, grad_f)
%LINE_SEARCH_LAMBDA Perform line search to find optimal step size
%   This function implements a line search algorithm to find the optimal
%   step size for gradient ascent optimization. It uses a doubling strategy
%   to find the maximum along the gradient direction while ensuring feasibility.
%
%   INPUT:
%   -> f - Objective function to maximize (function handle)
%   -> x_0 - Initial point for the search (2x1 vector)
%   -> t_init - Initial step size (scalar)
%   -> grad_f - Gradient function (function handle)
%
%   OUTPUT:
%   -> t_out - Optimal step size vector (2x1 vector)
%
%   ALGORITHM:
%   1. Start with initial step size
%   2. Double step size while function value increases and x >= 0
%   3. Revert last doubling
%   4. Optimize each dimension individually
%
%   NOTE: This implementation is specifically designed for 2D optimization
%   problems in the Stackelberg game framework.
%
%   NOTE: This documentation was enhanced using AI assistance.

    %% Phase 1: Find maximum along gradient direction
    % Save initial point and start line search
    x_init = x_0;
    x_last = double(x_0);
    
    % Calculate first step along gradient
    x_k = double(x_init + t_init * grad_f(x_init));
    
    % Initialize step size vector
    t_out = t_init * ones(2, 1);

    % Iteratively double step size while function value increases
    % and all coordinates remain non-negative
    while double(f(x_k)) > double(f(x_last)) && all(x_k >= 0)
        % Save current point for next iteration
        x_last = x_k;

        % Double the step size
        t_out = t_out * 2;
    
        % Calculate next point along gradient
        x_k = double(x_init + t_out .* grad_f(x_init));
    end

    % Revert the last doubling (we went too far)
    t_out = t_out / 2;

    %% Phase 2: Optimize each dimension individually
    for c = 1:2 % Works for 2D problems
        % Try doubling this dimension's step size
        t_out(c) = t_out(c) * 2;
        x_k = double(x_init + t_out .* grad_f(x_init));

        % Optimize this dimension while function increases and coordinate >= 0
        while double(f(x_k)) > double(f(x_last)) && x_k(c) >= 0
            x_last = x_k;
            t_out(c) = t_out(c) * 2;
            x_k = double(x_init + t_out .* grad_f(x_init));
        end

        % Revert the last doubling for this dimension
        t_out(c) = t_out(c) / 2;
    end
    
end
