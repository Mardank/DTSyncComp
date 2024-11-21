function out_put_h_k = gen_h_channels(K, sim_param, mc_iter_max)
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->

    out_put_h_k = zeros(K, mc_iter_max);
    for i = 1:mc_iter_max
        out_put_h_k(:, i) = calc_h_channel(K, sim_param);
    end
end