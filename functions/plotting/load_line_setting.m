function [color_lines, marker_lines, style_lines] = load_line_setting()
%LOAD_LINE_SETTING Return predefined line styling for plots
%   This function provides consistent line styling (colors, markers, styles)
%   for line plots in the compression-stackelberg project. The styles are
%   designed to be visually distinct and suitable for publication-quality plots.
%
%   OUTPUT:
%   -> color_lines - Line colors (1x6 string array)
%                    Colors: ["#CC0033", "#00629B", "#78BE20", "#772583", "#000000", "#FFCC33"]
%                    Names: [red, dark blue, light green, dark purple, black, yellow]
%   -> marker_lines - Line markers (1x6 string array)
%                     Markers: ["o", "x", "+", "^", "|", "*"]
%   -> style_lines - Line styles (1x6 string array)
%                    Styles: ["-", "-.", "--", ":", "--", "-."]
%
%   USAGE:
%   [colors, markers, styles] = load_line_setting();
%   plot(x, y, 'Color', colors(1), 'Marker', markers(1), 'LineStyle', styles(1));
%
%   NOTE: This ensures consistent line styling across all plots
%   for better visual coherence and publication quality.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    % Define color palette for line plots
    color_lines = ["#CC0033", "#00629B", "#78BE20", "#772583", "#000000", "#FFCC33"];
    % Color names: ["red", "dark blue", "light green", "dark purple", "black", "yellow"]
    
    % Define marker styles for different data series
    marker_lines = ["o", "x", "+", "^", "|", "*"];
    
    % Define line styles for different plot types
    style_lines = ["-", "-.", "--", ":", "--", "-."];
end

