function fig_out= plot_se_difference(T_total_over_l, bandwidth_k_over_l, lambda_k_over_l, l_iter, fug_num)
%PLOT_SE_DIFFERENCE Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    set(groot,'defaultAxesTickLabelInterpreter','latex'); 
    set(groot,'defaulttextinterpreter','latex');
    set(groot,'defaultLegendInterpreter','latex');

    fig_out = figure(fug_num);
    % fig_out.Position = [100 100 600 700];
    fig_out.Position(3:4) = [600 700];
    
    %% Plot total time
    diff_T_total = abs(diff(T_total_over_l(1:l_iter)));
    
    subplot(3,1,1)
    semilogy(1:l_iter-1, diff_T_total, 'LineWidth', 1.5)
    grid on
    legend({"$T_k^\mathrm{total}$"})
    xlabel('iteration $l$', 'Interpreter', 'latex')
    ylabel('$\Delta T_{total}^{(l)}$ [s]', 'Interpreter', 'latex')
    % title('Difference in the total time between two iterations')

    %% Plot bandwidth
    diff_bandwidth = abs(diff(bandwidth_k_over_l(:, 1:l_iter), [], 2));
    
    subplot(3,1,2)
    semilogy(1:l_iter-1, diff_bandwidth, 'LineWidth', 1.5)
    grid on
    legend({"$k=1$", "$k=2$", "$k=3$", "$k=4$"})
    xlabel('iteration $l$', 'Interpreter', 'latex')
    ylabel('$\Delta b_k^{(l)}$ [Hz]', 'Interpreter', 'latex')
    % title('Difference in the bandwidth between two iterations')

    %% Plot lambda
    diff_lambda_k = abs(diff(squeeze(lambda_k_over_l(:, 2, 1:l_iter+1)), [], 2));
    
    subplot(3,1,3)
    semilogy(1:l_iter, diff_lambda_k, 'LineWidth', 1.5)
    grid on
    legend({"$k=1$", "$k=2$", "$k=3$", "$k=4$"})
    xlabel('iteration $l$', 'Interpreter', 'latex')
    ylabel('$\Delta \lambda_{k,2}^{(l)}$', 'Interpreter', 'latex')
    % title('Difference in the dual variables between two iterations')
end

