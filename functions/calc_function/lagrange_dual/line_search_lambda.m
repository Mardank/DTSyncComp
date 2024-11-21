function t_out = line_search_lambda(f, x_0, t_init, grad_f)
%LINE_SEARCH_LAMBDA This function can be used to approximate the setp size
%in a gradient ascent search. Currently only works in two dimensions.
%   INPUT:
%   -> f = function on which line search should be applied
%   -> x_0 = the inital value for the search
%   -> t_init = the inital step size
%   -> grad_f = the gradient of the function f
%
%	OUTPUT:
%   -> t_out = step-size vector (2x1)

    %% Iteratively check for the maximum of the function f
    % by doubling the stepsize in each iteration for all 
    
    % Save inital x_0 in x_init and the x_last
    x_init = x_0;
    x_last = double(x_0);
    
    % Get the first estimate of the maxima
    x_k = double(x_init + t_init * grad_f(x_init));
    
    % Inital step-size
    t_out = t_init * ones(2, 1);

    % Iterate while the value of the function f increases and all x are
    % larger than zero
    while double(f(x_k)) > double(f(x_last)) && all(x_k >= 0)
        % Save the current x_k for the next iteration in x_last
        x_last = x_k;

        % Double the step-size
        t_out = t_out * 2;
    
        % Calculate the next 
        x_k = double(x_init + t_out .* grad_f(x_init));
    end

    % The revert the last update of the step size
    t_out = t_out /2;

    %% Check whether a single dimensions can be improved
    for c = 1:2 % (only works in two dimensions)
        t_out(c) = t_out(c) * 2;
        x_k = double(x_init + t_out .* grad_f(x_init));

        % Iterate over one dimension
        while double(f(x_k)) > double(f(x_last)) && x_k(c) >= 0
            x_last = x_k;
            t_out(c) = t_out(c) * 2;
            x_k = double(x_init + t_out .* grad_f(x_init));
        end

        % The revert the last update of the step size
        t_out(c) = t_out(c) / 2;
    end
    
end
