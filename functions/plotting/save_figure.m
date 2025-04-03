function save_figure(fig, base_path, name)
%SAVE_FIGURE Summary of this function goes here
%   Detailed explanation goes here

figure(fig);

saveas(gcf, fullfile(base_path, string(name) + ".png"))
saveas(gcf, fullfile(base_path, string(name)), 'epsc')
savefig(fullfile(base_path, string(name)))

end

