function save_figure(fig, base_path, file_name)
%SAVE_FIGURE Save figure in multiple formats
%   This function saves a figure in multiple formats (PNG, EPS, PDF, FIG)
%   to ensure compatibility with different applications and publication
%   requirements. All formats are saved to the specified directory.
%
%   INPUT:
%   -> fig - Figure handle to save
%   -> base_path - Directory path where to save the figure (string)
%   -> file_name - Name of the file without extension (string)
%
%   OUTPUT:
%   -> None (saves figure to disk in multiple formats)
%
%   SAVED FORMATS:
%   - PNG: Raster format for web and presentations
%   - EPS: Vector format for LaTeX documents
%   - PDF: High-quality vector format for publications
%   - FIG: MATLAB figure format for future editing
%
%   NOTE: This comprehensive saving ensures the figure can be used
%   in various contexts without format conversion issues.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Activate the specified figure
figure(fig);

% Save in PNG format for web and presentations
saveas(gcf, fullfile(base_path, [file_name, '.png']))

% Save in EPS format for LaTeX documents
saveas(gcf, fullfile(base_path, file_name), 'epsc')

% Save in PDF format for publications
exportgraphics(gcf, fullfile(base_path, [file_name, '.pdf']))

% Save in MATLAB FIG format for future editing
savefig(fullfile(base_path, file_name))
end

