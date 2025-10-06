function GU_pos_out = gen_GU_pos_mc(sim_param, BS_pos, K, N)
%GEN_GU_POS_MC Generate ground user positions for Monte Carlo simulations
%   This function generates random positions for ground users (GUs) in a
%   square area around the base station, ensuring minimum distance constraints
%   are satisfied. Positions are generated for multiple Monte Carlo iterations.
%
%   INPUT:
%   -> sim_param - Simulation parameters containing:
%                  length_flying_square: Size of the square area
%                  min_distance: Minimum distance from base station
%   -> BS_pos - Base station position (3x1 vector)
%   -> K - Number of ground users (scalar)
%   -> N - Number of Monte Carlo iterations (scalar)
%
%   OUTPUT:
%   -> GU_pos_out - Ground user positions (N x K x 2 matrix)
%                   First dimension: Monte Carlo iteration
%                   Second dimension: User index
%                   Third dimension: [x, y] coordinates
%
%   ALGORITHM:
%   1. Generate random points in square area
%   2. Filter points satisfying minimum distance constraint
%   3. Reshape to desired output format
%
%   NOTE: This function uses oversampling to ensure enough valid points
%   are generated while maintaining minimum distance constraints.
%
%   NOTE: This documentation was enhanced using AI assistance.

% Extract parameters
area_size = sim_param.length_flying_square;
min_distance = sim_param.min_distance;
num_points = K*N;
center_point = BS_pos(1:2).';

% Oversample: generate more points to ensure we get enough valid ones
oversample_factor = 3; % Increase if not enough valid points
batch_size = num_points * oversample_factor;

% Generate random points uniformly distributed in square area
random_points = rand(batch_size, 2) * area_size;

% Compute distances from base station center
distances = sqrt(sum((random_points - center_point).^2, 2));

% Filter points that satisfy minimum distance constraint
valid_points = random_points(distances >= min_distance, :);

% Check if we generated enough valid points
if size(valid_points, 1) < num_points
    error('Not enough valid points generated. Increase oversample_factor.');
end

% Reshape to output format: N iterations x K users x 2 coordinates
GU_pos_out = reshape(valid_points(1:num_points, :), [N, K, 2]);

end

