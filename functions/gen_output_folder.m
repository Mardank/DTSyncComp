function gen_output_folder(output_path)
%GEN_OUTPUT_FOLDER Summary of this function goes here
%   Detailed explanation goes here

if ~exist(output_path, 'dir')
    mkdir(output_path)
end

end
