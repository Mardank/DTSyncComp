function fig_out = plot_se_results(T_total_over_l, bandwidth_k_over_l, lambda_k_over_l, l_iter, fug_num)
%PLOT_SE_RESULTS Plots the completiontime, bandwidth and lambda2 over the
%iterations of the proposed stackelberg algorithm
%   INPUT::
%   -> T_total_over_l = completion time 
%   -> bandwidth_k_over_l = bandwidth for K=4
%   -> lambda_k_over_l = the dual variable lambda
%   -> l_iter = number of iteration used
%   -> fug_num = number of the figure
% 
%   OUTPUT:
%   -> fig_out = figure with number fig_num
    
    set(groot,'defaultAxesTickLabelInterpreter','latex'); 
    set(groot,'defaulttextinterpreter','latex');
    set(groot,'defaultLegendInterpreter','latex');

    fig_out = figure(fug_num);
    % fig_out.Position = [100 100 600 700];
    fig_out.Position(3:4) = [600 700];
    
    %% Plot total time
    subplot(3,1,1)
    start_L = 1;
    semilogy(start_L:l_iter, T_total_over_l(start_L:l_iter), 'LineWidth', 1.5)
    grid on
    legend({"$T_k^\mathrm{total}$"})
    xlabel('iteration $l$')
    ylabel('Total time: $T_{total}^{(l)}$ [s]')
    title('Total synchronization time over the iteration index l')
    
    %% Plot bandwidth
    subplot(3,1,2)
    plot(1:l_iter, bandwidth_k_over_l(:, 1:l_iter), 'LineWidth', 1.5)
    grid on
    legend({"$k=1$", "$k=2$", "$k=3$", "$k=4$"})
    xlabel('iteration $l$')
    ylabel('Bandwidth $b_k^{(l)}$ [Hz]')
    title('Bandwidth over the iteration $l$')
    
    %% Plot lambda
    subplot(3,1,3)
    semilogy(1:l_iter+1, squeeze(lambda_k_over_l(:, 2, 1:l_iter+1)), 'LineWidth', 1.5)
    grid on
    legend({"$k=1$", "$k=2$", "$k=3$", "$k=4$"})
    xlabel('iteration $l$')
    ylabel('Dual variable: $\lambda_{k,2}^{(l)}$')
    title('Dual variables over the iteration $l$')
    
end

