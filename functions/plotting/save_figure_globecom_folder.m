function save_figure_globecom_folder(fig, base_path_two, file_name)
%SAVE_FIGURE Summary of this function goes here
%   Detailed explanation goes here

figure(fig);

exportgraphics(gcf, fullfile(base_path_two, [file_name, '.pdf']))
% saveas(gcf, fullfile(base_path_two, file_name), 'epsc')

end

