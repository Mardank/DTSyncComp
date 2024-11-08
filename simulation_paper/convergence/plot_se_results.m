function fig_out = plot_se_results(T_total_over_l, bandwidth_k_over_l, lambda_k_over_l, l_iter, fug_num)
%PLOT_SE_RESULTS Summary of this function goes here
%   Detailed explanation goes here

    %% Plot total time
    fig_out = figure(fug_num);
    
    diff_T_total = abs(diff(T_total_over_l(1:l_iter)));
    
    subplot(3,2,1)
    start_L = 1;
    semilogy(start_L:l_iter, T_total_over_l(start_L:l_iter), 'LineWidth', 1.5)
    grid on
    xlabel('iteration l', 'Interpreter', 'latex')
    ylabel('Total time: $T_{total}^{(l)}$ [s]', 'Interpreter', 'latex')
    title('Total synchronization time over the iteration index l')
    
    subplot(3,2,2)
    semilogy(1:l_iter-1, diff_T_total, 'LineWidth', 1.5)
    grid on
    xlabel('iteration l', 'Interpreter', 'latex')
    ylabel('$\Delta T_{total}^{(l)}$ [s]', 'Interpreter', 'latex')
    title('Difference in the total time between two iterations')

    %% Plot bandwidth
    diff_bandwidth = diff(bandwidth_k_over_l(:, 1:l_iter), [], 2);
    
    subplot(3,2,3)
    plot(1:l_iter, bandwidth_k_over_l(:, 1:l_iter), 'LineWidth', 1.5)
    grid on
    xlabel('iteration l', 'Interpreter', 'latex')
    ylabel('Bandwidth $b_k^{(l)}$ [Hz]', 'Interpreter', 'latex')
    title('Bandwidth over the iteration index l')
    
    subplot(3,2,4)
    plot(1:l_iter-1, diff_bandwidth, 'LineWidth', 1.5)
    grid on
    xlabel('iteration l', 'Interpreter', 'latex')
    ylabel('$\Delta b_k^{(l)}$ [Hz]', 'Interpreter', 'latex')
    title('Difference in the bandwidth between two iterations')

    %% Plot 
    diff_lambda_k = abs(diff(squeeze(lambda_k_over_l(:, 2, 1:l_iter+1)), [], 2));
    
    subplot(3,2,5)
    semilogy(1:l_iter+1, squeeze(lambda_k_over_l(:, 2, 1:l_iter+1)), 'LineWidth', 1.5)
    grid on
    xlabel('iteration l', 'Interpreter', 'latex')
    ylabel('Dual variable: $\lambda_{k,2}^{(l)}$', 'Interpreter', 'latex')
    title('Dual variables over the iteration index l')
    
    subplot(3,2,6)
    semilogy(1:l_iter, diff_lambda_k, 'LineWidth', 1.5)
    grid on
    xlabel('iteration l', 'Interpreter', 'latex')
    ylabel('$\Delta \lambda_{k,2}^{(l)}$', 'Interpreter', 'latex')
    title('Difference in the dual variables between two iterations')
end

