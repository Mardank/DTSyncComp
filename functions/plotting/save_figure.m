function save_figure(fig, base_path, file_name)
%SAVE_FIGURE Summary of this function goes here
%   Detailed explanation goes here

figure(fig);

saveas(gcf, fullfile(base_path, [file_name, '.png']))
saveas(gcf, fullfile(base_path, file_name), 'epsc')
exportgraphics(gcf, fullfile(base_path, [file_name, '.pdf']))

savefig(fullfile(base_path, file_name))

end

