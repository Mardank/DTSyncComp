function gen_output_folder(output_path)
%GEN_OUTPUT_FOLDER Ensure that an output directory exists
%   Creates the directory at output_path if it does not already exist.
%
%   INPUT:
%   -> output_path - Target directory path (string/char)
%
%   OUTPUT:
%   -> None (creates folder on disk)

if ~exist(output_path, 'dir')
    mkdir(output_path)
end

end
