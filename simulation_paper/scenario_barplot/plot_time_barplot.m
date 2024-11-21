function figure_time_plot = plot_time_barplot(X, Y_time, base_path)
%PLOT_TIME_BARPLOT Summary of this function goes here
%   Detailed explanation goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    figure_time_plot = figure(2);
    
    bar(X,Y_time)
    grid on

    lgd = legend('max$\left(T_k^{total}\right)$');
    set(lgd, 'FontSize', 12);
    set(lgd, 'Location', 'northwest')

    ylabel('Max completion time $[s]$')
    title('Max completion time in different scenarios')
    
    save_figure(figure_time_plot, base_path, "scenario_time_barplot")
end

