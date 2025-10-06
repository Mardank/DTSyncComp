function colors_out = color_bars()
%COLOR_BARS Return predefined color palette for bar plots
%   This function provides a consistent color scheme for bar plots and
%   other visualizations in the compression-stackelberg project. The colors
%   are chosen to be visually distinct and accessible.
%
%   OUTPUT:
%   -> colors_out - Color palette (1x4 string array)
%                   Colors: ["#7cbfc6", "#f5b935", "#4bac35", "#3778c2"]
%                   Names: [turquoise, orange, dark green, light blue]
%
%   USAGE:
%   colors = color_bars();
%   bar(data, 'FaceColor', colors(1)); % Use first color
%
%   NOTE: This ensures consistent color schemes across all plots
%   in the project for better visual coherence.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Define color palette with hex codes for consistent visualization
    colors_out = ["#7cbfc6", "#f5b935", "#4bac35", "#3778c2"];
    % Color names: ["turquoise", "orange", "dark green", "light blue"]
end

