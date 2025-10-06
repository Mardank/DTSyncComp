function save_figure_globecom_folder(fig, base_path_two, file_name)
%SAVE_FIGURE_GLOBECOM_FOLDER Save figure in GLOBECOM publication format
%   This function saves a figure in PDF format optimized for GLOBECOM
%   conference publications. The function ensures high-quality output
%   suitable for academic papers and presentations.
%
%   INPUT:
%   -> fig - Figure handle to save
%   -> base_path_two - Directory path where to save the figure (string)
%   -> file_name - Name of the file without extension (string)
%
%   OUTPUT:
%   -> None (saves figure to disk)
%
%   SAVED FORMATS:
%   - PDF: High-quality vector format for publications
%
%   NOTE: This function is specifically designed for GLOBECOM conference
%   paper requirements and ensures publication-quality output.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Activate the specified figure
figure(fig);

% Save figure in PDF format for GLOBECOM publication
exportgraphics(gcf, fullfile(base_path_two, [file_name, '.pdf']))
% Alternative EPS format (commented out)
% saveas(gcf, fullfile(base_path_two, file_name), 'epsc')
end

