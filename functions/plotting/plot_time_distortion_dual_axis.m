function fig = plot_time_distortion_dual_axis(x_vals, time_vec, distortion_vec, x_label, varargin)
%PLOT_TIME_DISTORTION_DUAL_AXIS Plot time (left Y) and distortion (right Y).
% x_vals: [N x 1]
% time_vec: [N x 1]
% distortion_vec: [N x 1]
% x_label: char or string
% Name-Value:
%   'LegendLocation' - default 'east'
%   'LeftYLabel'     - default 'completion time'
%   'RightYLabel'    - default 'distortion measure'
%   'FigureHandle'   - reuse figure

    p = inputParser;
    addParameter(p, 'LegendLocation', 'best');
    addParameter(p, 'LeftYLabel', 'completion time');
    addParameter(p, 'RightYLabel', 'distortion measure');
    addParameter(p, 'LegendFontSize', 12);
    addParameter(p, 'FontSizeAxis', 15);
    addParameter(p, 'LineWidth', 1.25);
    addParameter(p, 'MarkerSize', 6);
    addParameter(p, 'FigureHandle', []);
    parse(p, varargin{:});

    % Basic validation
    if size(x_vals, 1) ~= size(time_vec, 1)
        error('plot_metrics_vs_param:dimensionMismatch', 'x_vals and data_matrix must have same row count');
    end
    if size(x_vals, 1) ~= size(distortion_vec, 1)
        error('plot_metrics_vs_param:dimensionMismatch', 'x_vals and data_matrix must have same row count');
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

    grid on
    hold on
    box on

    h = gobjects(size(distortion_vec, 2) + size(time_vec, 2), 1);
    xlabel(x_label)

    yyaxis left
    h(1) = plot(x_vals, time_vec(:,1), "-x", ...
        'LineWidth', p.Results.LineWidth, ...
        'MarkerSize', p.Results.MarkerSize, ...
        'DisplayName', '$T_k^\mathrm{total}$');
    ylabel(p.Results.LeftYLabel)

    yyaxis right
    h(2) = plot(x_vals, distortion_vec(:,1), "-x", ...
        'LineWidth', p.Results.LineWidth, ...
        'MarkerSize', p.Results.MarkerSize, ...
        'DisplayName', '$\max_{k} D_k(\beta_k)$');
    ylabel(p.Results.RightYLabel)

    yyaxis left
    h(3) = plot(x_vals, time_vec(:,2), "-o", ...
        'LineWidth', p.Results.LineWidth, ...
        'MarkerSize', p.Results.MarkerSize, ...
        'DisplayName', '$T_k^\mathrm{total} ~|~ 70\%$');

    yyaxis right
    h(4) = plot(x_vals, distortion_vec(:,2), "-o", ...
        'LineWidth', p.Results.LineWidth, ...
        'MarkerSize', p.Results.MarkerSize, ...
        'DisplayName', '$\max_{k} D_k(\beta_k) ~|~ 70\%$');

    yyaxis left
    h(5) = plot(x_vals, time_vec(:, 3), "--s", ...
        'LineWidth', p.Results.LineWidth, ...
        'MarkerSize', p.Results.MarkerSize, ...
        'DisplayName', '$T_k^\mathrm{total} ~|~ 0\%$');

    yyaxis right
    h(6) = plot(x_vals, distortion_vec(:, 3), "--s", ...
        'LineWidth', p.Results.LineWidth, ...
        'MarkerSize', p.Results.MarkerSize, ...
        'DisplayName', '$\max_{k} D_k(\beta_k) ~|~ 0\%$');


    lgd = legend(h, 'Location', p.Results.LegendLocation, 'FontSize', p.Results.LegendFontSize);
    try
        pos = lgd.Position;
    catch
    end

    try
        fontsize(fig, p.Results.FontSizeAxis, "points");
    catch
        % If fontsize utility is unavailable, skip gracefully
    end
end


