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
    addParameter(p, 'LegendLocation', 'east');
    addParameter(p, 'LeftYLabel', 'completion time');
    addParameter(p, 'RightYLabel', 'distortion measure');
    addParameter(p, 'FigureHandle', []);
    parse(p, varargin{:});

    if ~isequal(size(x_vals), size(time_vec)) || ~isequal(size(x_vals), size(distortion_vec))
        error('plot_time_distortion_dual_axis:dimensionMismatch', 'x, time, distortion must be same size');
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

    h = gobjects(2, 1);
    xlabel(x_label)

    yyaxis left
    h(1) = plot(x_vals, time_vec, 'LineWidth', 1.25, 'DisplayName', '$T_k^\mathrm{total}$');
    ylabel(p.Results.LeftYLabel)

    yyaxis right
    h(2) = plot(x_vals, distortion_vec, 'LineWidth', 1.25, 'DisplayName', '$\max_{k} D_k(\beta_k)$');
    ylabel(p.Results.RightYLabel)

    try
        fontsize(fig, scale=1.5);
    catch
    end

    lgd = legend(h, 'Location', p.Results.LegendLocation, 'FontSize', 15);
    try
        pos = lgd.Position; %#ok<NASGU>
    catch
    end
end


