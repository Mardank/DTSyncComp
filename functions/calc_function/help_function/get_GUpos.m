function [outputArg1,outputArg2] = get_GUpos(sim_param,BS_pos)
%GET_GUPOS Summary of this function goes here
%   Detailed explanation goes here

% Parameters
area_size = sim_param.length_flying_square;
min_distance = 100;
num_points = 3e5;
center_point = [50, 50];

% Oversample: generate more points to ensure we get enough valid ones
oversample_factor = 5; % Increase if not enough valid points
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
points = valid_points(1:num_points, :);

end

