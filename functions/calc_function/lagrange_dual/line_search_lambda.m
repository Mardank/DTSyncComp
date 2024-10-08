function t_out = line_search_lambda(f, x_0, t_init, grad_f)
%LINE_SEARCH_LAMBDA Summary of this function goes here
%   Detailed explanation goes here

    x_init = x_0;
    x_last = double(x_0);
    x_k = double(x_init + t_init * grad_f(x_init));
    t_out = t_init * ones(2, 1);

    while double(f(x_k)) > double(f(x_last)) && all(x_k >= 0)
        x_last = x_k;
        t_out = t_out * 2;

        x_k = double(x_init + t_out .* grad_f(x_init));

        % double(f(x_k))
    end

    t_out = t_out /2;

    for c = 1:2
        t_out(c) = t_out(c) * 2;
        x_k = double(x_init + t_out .* grad_f(x_init));

        while double(f(x_k)) > double(f(x_last)) && x_k(c) >= 0
            x_last = x_k;
            t_out(c) = t_out(c) * 2;

            x_k = double(x_init + t_out .* grad_f(x_init));

            % double(f(x_k))
        end

        t_out(c) = t_out(c) / 2;
    end
    
end
