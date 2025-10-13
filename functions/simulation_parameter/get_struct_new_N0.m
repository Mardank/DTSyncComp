function sim_struct_out = get_struct_new_N0(sim_struct, N_0_new)
%GET_STRUCT_NEW_N0 Update simulation structure for new noise power spectral density N_0
%   This function takes an existing simulation structure and adapts it to a
%   new noise power spectral density N_0_new. It preserves all other parameters
%   and settings while updating only the N_0 parameter that affects channel
%   calculations and achievable rates.
%
%   INPUT:
%   -> sim_struct - Current simulation structure containing:
%                   K: Number of users
%                   sim_param: Simulation parameters (including current N_0)
%                   sim_setting: Simulation settings
%                   sim_env: Environment structure
%                   channel_h_k: Channel fading coefficients
%                   GU_pos_MC: User positions
%                   baseline_mode: Optimization mode
%                   status_string: Current status
%
%   -> N_0_new - Desired noise power spectral density (scalar, positive)
%                Can be provided in linear units (W/Hz) or dB units
%
%   OUTPUT:
%   -> sim_struct_out - Updated simulation structure with:
%                       sim_param.N_0 updated to N_0_new
%                       All other parameters preserved (unchanged)
%                       status_string updated to reflect the change
%
%   EXAMPLES:
%   % Create initial structure
%   sim_struct = get_complete_struct(4, 0.4);
%
%   % Update N_0 to -80 dBm/Hz (lower noise)
%   sim_struct_low_noise = get_struct_new_N0(sim_struct, db2pow(-80) * 1e-3);
%
%   % Update N_0 to -100 dBm/Hz (very low noise)
%   sim_struct_very_low_noise = get_struct_new_N0(sim_struct, db2pow(-100) * 1e-3);
%
%   NOTE: This function efficiently updates only the N_0 parameter.
%   All channel and position data remain unchanged since N_0 only affects
%   the channel constant c_k calculation, not the channel gain H_k.
%
%   NOTE: This documentation was enhanced using AI assistance.

    % Validate input
    if ~isnumeric(N_0_new) || ~isscalar(N_0_new) || N_0_new <= 0
        error('N_0_new must be a positive scalar');
    end
    
    % Get current N_0 for comparison
    N_0_current = sim_struct.sim_param.N_0;
    
    % If N_0_new equals N_0_current, return unchanged structure
    if abs(N_0_new - N_0_current) < eps
        sim_struct_out = sim_struct;
        return;
    end
    
    % Copy the input structure to preserve all fields
    sim_struct_out = sim_struct;
    
    % Update only the N_0 parameter
    sim_struct_out.sim_param.N_0 = N_0_new;
    
    % Update status string to reflect the change
    sim_struct_out.status_string = sprintf('Updated N_0 from %.2e to %.2e W/Hz', N_0_current, N_0_new);
    
end
