function GU_pos_out = gen_GU_pos_mc(sim_param, BS_pos, K, N)
%GET_GUPOS Summary of this function goes here
%   Detailed explanation goes here

% Parameters
area_size = sim_param.length_flying_square;
min_distance = sim_param.min_distance;
num_points = K*N;
center_point = BS_pos(1:2).';

% Oversample: generate more points to ensure we get enough valid ones
oversample_factor = 3; % Increase if not enough valid points
batch_size = num_points * oversample_factor;

% Generate random points
random_points = rand(batch_size, 2) * area_size;

% Compute distances from center point
distances = sqrt(sum((random_points - center_point).^2, 2));

% Filter points with sufficient distance
valid_points = random_points(distances >= min_distance, :);

% Check if we got enough points
if size(valid_points, 1) < num_points
    error('Not enough valid points generated. Increase oversample_factor.');
end

% Take the first 1000 valid points
GU_pos_out = reshape(valid_points(1:num_points, :), [N, K, 2]);

end

