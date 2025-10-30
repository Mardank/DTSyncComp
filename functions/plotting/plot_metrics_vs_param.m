function fig = plot_metrics_vs_param(x_vals, data_matrix, legend_labels, x_label, y_label, varargin)
%PLOT_METRICS_VS_PARAM Plot metrics versus a swept parameter.
% x_vals: [N x 1] numeric vector (parameter values)
% data_matrix: [N x S] numeric matrix (one column per scheme)
% legend_labels: {1 x S} cell array of labels for each scheme
% x_label, y_label: labels (support LaTeX)
% Name-Value:
%   'XScale'           - 'linear' (default) or 'log'
%   'LegendLocation'   - e.g., 'best' (default), 'northwest'
%   'FigureHandle'     - existing figure handle to reuse
%   'LineStyleMap'     - numeric index mapping into style arrays
%   'LegendFontSize'   - font size for legend (default 12)
%   'PlotOrder'        - array defining plotting order of series (default 1:num_series)

    p = inputParser;
    addParameter(p, 'XScale', 'linear');
    addParameter(p, 'YScale', 'linear');
    addParameter(p, 'LegendLocation', 'best');
    addParameter(p, 'FigureHandle', []);
    addParameter(p, 'LineStyleMap', []);
    addParameter(p, 'LegendFontSize', 14);
    addParameter(p, 'FontSizeAxis', 15);
    addParameter(p, 'LineWidth', 1.5);
    addParameter(p, 'MarkerSize', 6);
    addParameter(p, 'PlotOrder', []);
    parse(p, varargin{:});

    % Basic validation
    if size(x_vals, 1) ~= size(data_matrix, 1)
        error('plot_metrics_vs_param:dimensionMismatch', 'x_vals and data_matrix must have same row count');
    end
    if size(data_matrix, 2) ~= numel(legend_labels)
        error('plot_metrics_vs_param:legendMismatch', 'legend_labels count must match number of series');
    end

    % Global LaTeX interpreters
    set(groot, 'defaultAxesTickLabelInterpreter', 'latex');
    set(groot, 'defaulttextinterpreter', 'latex');
    set(groot, 'defaultLegendInterpreter', 'latex');

    [color_lines, marker_lines, style_lines] = load_line_setting();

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

    num_series = size(data_matrix, 2);
    h = gobjects(num_series, 1);

    % Optional remapping
    if isempty(p.Results.LineStyleMap)
        styleMap = 1:num_series;
    else
        styleMap = p.Results.LineStyleMap;
    end

    % Plot order
    if isempty(p.Results.PlotOrder)
        plotOrder = 1:num_series;
    else
        plotOrder = p.Results.PlotOrder;
        if length(plotOrder) ~= num_series
            error('plot_metrics_vs_param:plotOrderMismatch', 'PlotOrder must have same length as number of series');
        end
    end

    for s = plotOrder
        h(s) = plot(x_vals, data_matrix(:, s), ...
            'Color', color_lines(styleMap(s)), ...
            'Marker', marker_lines(styleMap(s)), ...
            'LineWidth', p.Results.LineWidth, ...
            'MarkerSize', p.Results.MarkerSize, ...
            'LineStyle', style_lines(styleMap(s)), ...
            'DisplayName', legend_labels{s});
    end

    if strcmpi(p.Results.XScale, 'log')
        set(gca, 'XScale', 'log');
    end

    if strcmpi(p.Results.YScale, 'log')
        set(gca, 'YScale', 'log');
    end

    xlabel(x_label)
    ylabel(y_label)

    lgd = legend(h, 'Location', p.Results.LegendLocation, 'FontSize', p.Results.LegendFontSize);

    try
        fontsize(fig, p.Results.FontSizeAxis, "points");
    catch
        % If fontsize utility is unavailable, skip gracefully
    end

    try
        set(lgd, 'FontSize', p.Results.LegendFontSize);
    catch
    end
end
