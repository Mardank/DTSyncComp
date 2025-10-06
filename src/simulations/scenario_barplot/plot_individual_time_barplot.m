function figure_individual_plot = plot_individual_time_barplot(text_barplot, T_stacked, base_path, K)
%PLOT_INDIVIDUAL_TIME Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    figure_individual_plot = figure(3);
    bars_color = color_bars();
    
    newY = reshape([reshape(T_stacked,4,[]); zeros(1,numel(T_stacked)/4)],[],3);
    b = bar(newY,'stacked');
    num_scenarios = length(text_barplot);
    xlim([0 num_scenarios*(K+1)])
    set(gca,'XTick',(K+1)/2:(K+1):num_scenarios*(K+1))
    set(gca,'XTickLabel', text_barplot)
    grid on

    for j = 1:3
        b(j).FaceColor = bars_color(j+1);
    end

    ylabel('average time [s]')
    lgd = legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$');
    set(lgd, 'FontSize',12);
    lgd.Location = 'northwest';
    lgd.Position(4) = 0.16;
    title('$\textbf{Time required in different scenarios}$')
    
    save_figure(figure_individual_plot, base_path, "scenario_individual_time_barplot")

end

