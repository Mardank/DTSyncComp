function fig_T_over_power = plot_avg_T_over_power(range_power, avg_T_over_power_stackelberg)
%LOAD_LINE_SETTING Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
    [color_lines, marker_lines, style_lines] = load_line_setting();

    fig_T_over_power = figure();
    lines_T = semilogy(range_power, avg_T_over_power_stackelberg(:, calc_schemes), ...
        'LineWidth', 1.5);
    title("\textbf{The completion time over the transmit power}", ...
            "\textbf{for different baseline schemes}")
    legend(added_legend, 'Location', 'northeast')
    xlabel("transmit power $p_k$ [W]")
    ylabel("max completion time")
    grid on
    
    for lines_iter = 1:length(lines_T)
        lines_T(lines_iter).Color = color_lines(calc_schemes(lines_iter));
        lines_T(lines_iter).Marker = marker_lines(calc_schemes(lines_iter));
        lines_T(lines_iter).LineStyle = style_lines(calc_schemes(lines_iter));
    end 
    
    saveas(gcf, fullfile(base_path, [file_name, '.png']))
    saveas(gcf, fullfile(base_path, file_name), 'epsc')
    savefig(fullfile(base_path, file_name))
end

