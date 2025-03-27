function data_k_out = get_data_k(K, var_source_k, num_source_symbols_k)
%GET_DATA_K Summary of this function goes here
%   Detailed explanation goes here

data_k_out = ones(K, 1);

for i = 1:K
    data_k_out(i) = num_source_symbols_k(i) .* ceil(calc_entropy_gaussian(var_source_k(i)));
end

end

