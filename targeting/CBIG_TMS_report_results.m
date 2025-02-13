function CBIG_TMS_report_results(params)

% CBIG_TMS_report_results(params)
%
% This function reports the results of the TMS targetting and saves the results in a text file.
%
% Input:
%   params: structure with the following fields
%       M1_out_dir: directory containing the M1 targetting results
%       target_out_dir: directory containing the FC-guided DLPFC targetting results
%       BeamF3_output_file: file containing the BeamF3 targetting results
%       subname: subject name
%       outskin_mesh_file: path to the outskin mesh file
%
% Output:
%   The results are saved in a text file in the target_out_dir:
%       [subname]_MSHBM_target_coordinates_report.txt
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

% load M1 results
if (params.reduce_mem_flag == 0)
    M1_centroid_data = load(fullfile(params.M1_out_dir, 'MSHBM_target_results', 'M1_target_results.mat'));
    % load target results
    target_centroid_data = load(fullfile(params.target_out_dir, 'MSHBM_scalp_target_results', 'MSHBM_target_results.mat'));
else
    M1_centroid_data = load(fullfile(params.M1_out_dir, 'MSHBM_target_results_LITE', 'M1_target_results.mat'));
    % load target results
    target_centroid_data = load(fullfile(params.target_out_dir, 'MSHBM_scalp_target_results_LITE', 'MSHBM_target_results.mat'));
end
% check if there are more than 3 targets, if so, only keep the first 3, else keep all
num_M1 = size(M1_centroid_data.cen_info.cenRAS,1);
if num_M1 > 3
    M1_centroid_ras = M1_centroid_data.cen_info.cenRAS(1:3,:);
else
    M1_centroid_ras = M1_centroid_data.cen_info.cenRAS;
end

% Find unique rows without reordering and preserving the first occurrence
[C, ia, ~] = unique(target_centroid_data.Opt.cenRAS, 'rows', 'stable');
% Extract the unique rows in their original order
unique_targets = target_centroid_data.Opt.cenRAS(ia, :);
% check if there are more than 3 targets, if so, only keep the first 3, else keep all
num_targets = size(unique_targets,1);
if num_targets > 3
    target_centroid_ras = unique_targets(1:3,:);
else
    target_centroid_ras = unique_targets;
end


scalp_dist_M1 = CBIG_TMS_cal_scalp_distance_ras(params.outskin_mesh_file, M1_centroid_ras');
scalp_dist_target = CBIG_TMS_cal_scalp_distance_ras(params.outskin_mesh_file, target_centroid_ras');
[scalp_dist_target,idx] = sort(scalp_dist_target,'ascend');
target_centroid_ras = target_centroid_ras(idx,:);

M1_T = array2table(M1_centroid_ras, 'VariableNames', {'x', 'y', 'z'});
M1_scalp_dist = mean(scalp_dist_M1);
M1_target_dist = scalp_dist_target - M1_scalp_dist;
AddMT = round(M1_target_dist*3);
target_T = array2table([target_centroid_ras scalp_dist_target M1_target_dist AddMT], 'VariableNames', {'x', 'y', 'z', 'distance_to_scalp', 'distance_to_M1', 'add_MT'});

% print results
if (params.reduce_mem_flag == 0)
    txt_file = fullfile(params.target_out_dir, 'MSHBM_scalp_target_results', [params.subname '_MSHBM_target_coordinates_report.txt']);
else
    txt_file = fullfile(params.target_out_dir, 'MSHBM_scalp_target_results_LITE', [params.subname '_MSHBM_target_coordinates_report.txt']);
end
disp('============== M1 coordinates ============== ')
disp(M1_T)
disp('============ FC Target coordinates ============ ')
disp(target_T)

% Save the results in a text file
save_table(txt_file, M1_T, target_T);
end


function save_table(txt_file, T1,T2)
 % Create tables from the matrices

% Convert tables to cell arrays
C1 = table2cell(T1);
C2 = table2cell(T2);

% Open a file for writing
fileID = fopen(txt_file, 'w');

% Write header for the first table
fprintf(fileID, 'M1 coordinates\n');
fprintf(fileID, '%s\t%s\t%s\n', T1.Properties.VariableNames{:});

% Write the first table to the file
for i = 1:size(C1, 1)
    fprintf(fileID, '%.2f\t%.2f\t%.2f\n', C1{i, :});
end

% Write a separator
fprintf(fileID, '--------------------\n');

% Write header for the first table
fprintf(fileID, 'FC Target coordinates\n');
fprintf(fileID, '%s\t%s\t%s\t%s\t%s\t%s\n', T2.Properties.VariableNames{:});

% Write the second table to the file
for i = 1:size(C2, 1)
    fprintf(fileID, '%.2f\t%.2f\t%.2f\t%.2f\t\t\t%.2f\t\t%.2f\n', C2{i, :});
end

% Close the file
fclose(fileID);

end