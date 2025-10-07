function fig = plot_time_distortion_composite(x_vals, time_vec, distortion_vec, alpha, x_label, varargin)
%PLOT_TIME_DISTORTION_COMPOSITE Plot time, scaled distortion, and their sum.
% x_vals: [N x 1]
% time_vec: [N x 1]
% distortion_vec: [N x 1]
% alpha: scalar multiplier for distortion
% x_label: char or string
% Name-Value:
%   'LegendLocation' - default 'best'
%   'XScale'         - 'linear' (default) or 'log'
%   'Labels'         - {1x3} override default labels
%   'FigureHandle'   - reuse figure

    p = inputParser;
    addParameter(p, 'LegendLocation', 'best');
    addParameter(p, 'LegendFontSize', 12);
    addParameter(p, 'XScale', 'linear');
    addParameter(p, 'Labels', {'distorion', 'completion time', 'time + distortion'});
    addParameter(p, 'FigureHandle', []);
    parse(p, varargin{:});

    if ~isscalar(alpha)
        error('plot_time_distortion_composite:alphaScalar', 'alpha must be a scalar');
    end
    if ~isequal(size(x_vals), size(time_vec)) || ~isequal(size(x_vals), size(distortion_vec))
        error('plot_time_distortion_composite:dimensionMismatch', 'x, time, distortion must be same size');
    end

    set(groot, 'defaultAxesTickLabelInterpreter', 'latex');
    set(groot, 'defaulttextinterpreter', 'latex');
    set(groot, 'defaultLegendInterpreter', 'latex');

    if isempty(p.Results.FigureHandle)
        fig = figure();
    else
        fig = p.Results.FigureHandle;
        figure(fig);
        clf(fig);
    end

    hold on
    grid on
    box on

    scaled_distortion = alpha .* distortion_vec;
    total_metric = time_vec + scaled_distortion;

    plot(x_vals, [scaled_distortion, time_vec, total_metric]);
    lgd = legend(p.Results.Labels{:});

    if strcmpi(p.Results.XScale, 'log')
        set(gca, 'XScale', 'log');
    end

    xlabel(x_label)

    try
        fontsize(fig, scale=1.2);
    catch
    end
    try
        set(lgd, 'FontSize', p.Results.LegendFontSize, 'Location', p.Results.LegendLocation);
    catch
    end
end


