function [M1_T, target_T] = CBIG_TMS_report_results(params)

% CBIG_TMS_report_results(params)
%
% This function reports the results of the TMS targetting and saves the results in a text file.
%
% Input:
%   params: structure with the following fields
%       M1_out_dir: directory containing the M1 targetting results
%       target_out_dir: directory containing the FC-guided DLPFC targetting results
%       subname: subject name
%       outskin_mesh_file: path to the outskin mesh file
%
% Output:
%   The results are saved in a text file in the target_out_dir:
%       [subname]_MSHBM_target_coordinates_report.txt
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

if (params.reduce_mem_flag == 0)
    params.report_dir = fullfile(params.target_out_dir, 'MSHBM_scalp_target_results', 'report');
else
    params.report_dir = fullfile(params.target_out_dir, 'MSHBM_scalp_target_results_LITE', 'report');
end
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

% check if there are more than 3 targets, if so, only keep the first 3, else keep all
%num_targets = size(unique_targets,1);
%if num_targets > 3
%    target_centroid_ras = unique_targets(1:3,:);
%else
%    target_centroid_ras = unique_targets;
%end
% check if report_dir exists, if not, create it
if ~exist(params.report_dir, 'dir')
    mkdir(params.report_dir);
end

[scalp_dist_M1, scalp_M1_entry] = CBIG_TMS_cal_scalp_distance_ras(params.outskin_mesh_file, M1_centroid_ras');
[scalp_dist_target, scalp_target_entry] = CBIG_TMS_cal_scalp_distance_ras(params.outskin_mesh_file, target_centroid_ras');
[scalp_dist_target,idx] = sort(scalp_dist_target,'ascend');
target_centroid_ras = target_centroid_ras(idx,:);
scalp_M1_entry = scalp_M1_entry';
scalp_target_entry = scalp_target_entry';
scalp_target_entry = scalp_target_entry(idx,:);

% Loop through targets, and keep three targets are at least 2mm apart
target_flag = 0;
target_centroid_ras = target_centroid_ras(1,:);
target_count = 1;
while target_flag == 0
    curr_target_ras = unique_targets(target_count,:);
    % find the minimum distance between the current target and target_centroid_ras
    dist = min(pdist2(curr_target_ras, target_centroid_ras));
    % if the distance is more than 2mm, add the current target to target_centroid_ras
    if dist >= 2
        target_centroid_ras = [target_centroid_ras; curr_target_ras];
    end
    % if there are more than 3 targets, break the loop
    if size(target_centroid_ras,1) == 3 || target_count == size(unique_targets,1)
        target_flag = 1;
    end
    target_count = target_count + 1;
end
[scalp_dist_target, scalp_target_entry] = CBIG_TMS_cal_scalp_distance_ras(params.outskin_mesh_file, target_centroid_ras');
scalp_target_entry = scalp_target_entry';

M1_T = array2table(M1_centroid_ras, 'VariableNames', {'x', 'y', 'z'});
M1_scalp_dist = mean(scalp_dist_M1);
M1_target_dist = scalp_dist_target - M1_scalp_dist;
AddMT = round(M1_target_dist*3);
target_T = array2table([target_centroid_ras scalp_dist_target M1_target_dist AddMT], 'VariableNames', {'x', 'y', 'z', 'distance_to_scalp', 'distance_to_M1', 'add_MT'});

% print results
txt_file = fullfile(params.report_dir, [params.subname '_MSHBM_target_coordinates_report.txt']);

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


    