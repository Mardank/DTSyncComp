function distortion_measure_out = func_distortion_measure(distortion_k, ~)
%FUNC_DISTORTION_MEASURE Calculate system-wide distortion measure
%   This function computes the overall distortion measure for the system
%   by taking the maximum distortion across all users. This represents
%   the worst-case distortion constraint that must be satisfied.
%
%   INPUT:
%   -> distortion_k - Distortion for each user (Kx1 vector)
%   -> ~ - Simulation structure (not used in calculation)
%
%   OUTPUT:
%   -> distortion_measure_out - Maximum distortion across all users (scalar)
%
%   FORMULA:
%   D_max = max(D_1, D_2, ..., D_K)
%   where D_k is the distortion for user k
%
%   NOTE: This implements a max-min fairness approach where the system
%   performance is limited by the user with the highest distortion.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Calculate the maximum distortion across all users
distortion_measure_out = max(distortion_k);

end

