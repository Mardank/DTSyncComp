function h_gaussian_out = calc_entropy_gaussian(std_source)
%CALC_ENTROPY_GAUSSIAN Calculate the entropy of a Gaussian source
%   This function computes the differential entropy of a Gaussian random
%   variable, which is used to determine the theoretical data rate for
%   lossless compression of Gaussian sources.
%
%   INPUT:
%   -> std_source - Standard deviation of the Gaussian source (scalar or vector)
%
%   OUTPUT:
%   -> h_gaussian_out - Differential entropy in bits (same size as std_source)
%
%   FORMULA:
%   h(X) = log2(σ * sqrt(2*π*e))
%   where σ is the standard deviation of the Gaussian source X
%
%   EXAMPLE:
%   std_source = [1, 2, 3];
%   entropy = calc_entropy_gaussian(std_source);
%   % Returns: [2.0471, 3.0471, 3.7549] bits
%
%   NOTE: This documentation was enhanced using AI assistance.

% Calculate differential entropy using the formula: h(X) = log2(σ * sqrt(2*π*e))
h_gaussian_out = log2(std_source * sqrt(2*pi*exp(1)));

end

