function plot_single_individual_time(T_stacked, X, Y_beta, base_path, K)
%PLOT_SINGLE_INDIVIDUAL_TIME Summary of this function goes here
%   Detailed explanation goes here
    
    X_sensor = ["$k = 1$", "$k = 2$", "$k = 3$", "$k = 4$"];
    bars_color = color_bars();

    for i = 1:K
        range_plot = (i-1)*K+1 : i*K;
        
        fig_tmp = figure;
        fig_tmp.Position(3:4) = [700, 400];

        subplot(1,2,1)
        b_beta = bar(X_sensor,Y_beta(i, 1:K));
        b_beta.FaceColor = bars_color(1);

        ylim([1 2.5])
        legend('$\beta_k$');
        ylabel('compression ratio $\beta_k$')
        grid on


        subplot(1,2,2)
        b = bar(X_sensor, T_stacked(range_plot, :), "stacked");
        lgd = legend('$T_k^\mathrm{comp}$', '$T_k^\mathrm{tr}$', '$T_k^\mathrm{DT}$');
        ylim([0 50])
        set(lgd, 'FontSize', 12);
        ylabel('completion time [s]')
        grid on
    
        for j = 1:3
            b(j).FaceColor = bars_color(j+1);
        end

        if i ~= 1
            tile_str = sprintf("Results in scenario with changed %s", X(i));
        else
            tile_str = "Results in the default scenario";
        end
        sgtitle(tile_str)

        file_name = sprintf('plot_slides_SC%d', i);
        save_figure(fig_tmp, base_path, file_name)
    end
end

