function h_gaussian_out = calc_entropy_gaussian(std_source)
%CALC_ENTROPY_GAUSSIAN Summary of this function goes here
%   Detailed explanation goes here

h_gaussian_out = log2(std_source * sqrt(2*pi*exp(1)));

end

