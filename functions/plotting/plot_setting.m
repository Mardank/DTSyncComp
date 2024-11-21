function fig_out = plot_setting(sim_struct)
%PLOT_TRAJECTORY Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    sim_env = sim_struct.sim_env;
        
    fig_out = figure;
    
    hold on
    plot(sim_env.GU_pos(1, :), sim_env.GU_pos(2, :), 'vb')
    plot(sim_env.BS_pos(1,:), sim_env.BS_pos(2, :), 'or')
    
    xlabel('x [m]')
    xlim([min([sim_env.GU_pos(1, :),sim_env.BS_pos(1, :)] - 10), ...
	      max([sim_env.GU_pos(1, :), sim_env.BS_pos(1, :)] + 10)])
    ylabel('y [m]')
    ylim([min([sim_env.GU_pos(2, :),sim_env.BS_pos(2, :)] - 10), ...
	      max([sim_env.GU_pos(2, :), sim_env.BS_pos(2, :)] + 10)])
    
    legend('GU', 'BS', 'Location', 'east')
    grid on
    title("Simulation Scenario")

end