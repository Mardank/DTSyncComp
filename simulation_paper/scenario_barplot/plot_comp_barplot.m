function fig_beta_plot = plot_comp_barplot(X, Y_beta, base_path)
%PLOT_COMP_BARPLOT Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
    fig_beta_plot = figure(1);
    
    bar(X,Y_beta);
    
    grid on
    ylim([1 2.5])
    lgd = legend('$\beta_1$', '$\beta_2$', '$\beta_3$', '$\beta_4$');
    colororder('reef')
    set(lgd, 'FontSize', 12);

    ylabel('Compression ratio $\beta_k$')
    title('Compression ratio $\beta_k$ in different scenarios')
    
    save_figure(fig_beta_plot, base_path, "scenario_comp_barplot")
end

