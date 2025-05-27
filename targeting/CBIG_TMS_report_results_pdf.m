function [M1_T, target_T] = CBIG_TMS_report_results_pdf(params)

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
%% PDF report

% read indivividual pial surface
[ANAT_DIR, subname] = fileparts(params.RECON_ALL_DIR);
lh_mesh = CBIG_TMS_read_ind_surf_mesh('lh', subname, 'pial', ANAT_DIR);
rh_mesh = CBIG_TMS_read_ind_surf_mesh('rh', subname, 'pial', ANAT_DIR);
points_set = [M1_centroid_ras; scalp_M1_entry; target_centroid_ras(:,:); scalp_target_entry(:,:)];
tk_points_set = CBIG_TMS_convert_ras2tkras(points_set, params.orig_mri_file);
[lh_mesh_rt, rh_mesh_rt, tk_points_set_rt] = CBIG_TMS_reorient_mesh_standard_space(lh_mesh,rh_mesh, tk_points_set);

% read individual brain networks
[lh_labels, lh_ct] = CBIG_read_annotation(fullfile(params.RECON_ALL_DIR, 'label', 'lh.MSHBM17net.annot'));
[rh_labels, rh_ct] = CBIG_read_annotation(fullfile(params.RECON_ALL_DIR, 'label', 'rh.MSHBM17net.annot'));
lh_labels(lh_labels==0)=1;
rh_labels(rh_labels==0)=1;

% 1. plot 1x4 figure showing individual brain networks and show the network size

disp('============ Individual Brain Networks ============')

CBIG_TMS_report_brain_networks_ind_surf(lh_mesh_rt,lh_labels,rh_mesh_rt,rh_labels,lh_ct.table(:,1:3)./255, params.report_dir);

CBIG_TMS_report_piechart(lh_labels, rh_labels, lh_ct.table(2:end,1:3)./255);
print(gcf, fullfile(params.report_dir, 'NetworkPiechart.png'),'-dpng',['-r', '300']);

% 2. plot MRI slices showing target locations

disp('============ MRI Slices ============')

CBIG_TMS_report_MRI_slice(params, M1_T, target_T);

% 3. plot the target entry points on the brain 
% read individual brain networks
target_info.M1_centroid_ras_rt = tk_points_set_rt(1:size(M1_centroid_ras,1),:);
target_info.scalp_M1_entry_rt = tk_points_set_rt(size(M1_centroid_ras,1)+1:size(M1_centroid_ras,1)*2,:);
target_info.target_centroid_ras_rt = tk_points_set_rt(size(M1_centroid_ras,1)*2+1:size(M1_centroid_ras,1)*2+size(target_centroid_ras,1),:);
target_info.scalp_target_entry_rt = tk_points_set_rt(size(M1_centroid_ras,1)*2+size(target_centroid_ras,1)+1:end,:);
target_info.M1_centroid_ras = M1_centroid_ras;
target_info.scalp_M1_entry = scalp_M1_entry;
target_info.target_centroid_ras = target_centroid_ras;
target_info.scalp_target_entry = scalp_target_entry;
%target_info.target_centroid_ras_rt = tk_points_set_rt(size(M1_centroid_ras,1)*2+1,:);
%target_info.scalp_target_entry_rt = tk_points_set_rt(size(M1_centroid_ras,1)*2+size(target_centroid_ras,1)+1,:);

disp('============ Target Entry Points ============')
CBIG_TMS_report_target_entry(params, lh_mesh_rt, rh_mesh_rt, target_info);

% 4. read in the FC within DLOFC
for r = 1:length(params.seed_map_file)
    curr_FC_val = MRIread(params.seed_map_file{r});
    if r == 1
        FC_val = curr_FC_val.vol;
    else
        FC_val = FC_val + curr_FC_val.vol;
    end
end
FC_val = FC_val / length(params.seed_map_file);

% convert RAS to MAT
ref_vol = MRIread(params.refnii);
target_centroid_vox = CBIG_ConvertRas2Vox(target_centroid_ras', ref_vol.vox2ras);
target_centroid_vox = round(target_centroid_vox);
target_centroid_mat = [target_centroid_vox(2,:)+1; target_centroid_vox(1,:)+1; target_centroid_vox(3,:)+1];
target_centroid_val = FC_val(sub2ind(size(FC_val),target_centroid_mat(1,:),target_centroid_mat(2,:),target_centroid_mat(3,:)));

disp('============ FC of targets ============ ')
disp(target_centroid_val)

mask_file = MRIread(params.DLPFC_mask_file);
gm_vol = MRIread(params.gmmask);
FC_val = FC_val(mask_file.vol.*gm_vol.vol == 1);
% plot distribution of FC values and draw vertical lines of target centroid values
%figure;
%histogram(FC_val, 100);
%hold on;
%for i = 1:size(target_centroid_val, 2)
%    xline(target_centroid_val(i), 'r', 'LineWidth', 2);
%end
%title('FC values of targets');
% the percentile of the target centroid values
for i = 1:size(target_centroid_val, 2)
    FC_percentile(i) = sum(FC_val < target_centroid_val(i)) / length(FC_val);
end

% visualize the percentile
show_percentile_metric(FC_percentile(1), 'Connectivity Strength (%)');
% Save the figure
print(gcf, fullfile(params.report_dir, 'FCPercentile.png'),'-dpng',['-r', '300']);

% 5. show percentile of scalp dist
params.MSHBM.vol = mask_file.vol.*gm_vol.vol;
% do a subsample with factor 3
subsample_mask = zeros(size(params.MSHBM.vol));
subsample_mask(1:3:end, 1:3:end, 1:3:end) = 1;
params.MSHBM.vol = params.MSHBM.vol .* subsample_mask;

params.vox2ras = ref_vol.vox2ras;
params = CBIG_TMS_cal_scalp_distance(params);
scalp_dist = params.scalp_dist.vol(params.MSHBM.vol==1);
for i = 1:size(target_centroid_ras, 1)
    dist_percentile(i) = sum(scalp_dist < scalp_dist_target(i)) / length(scalp_dist);
end
disp('============ Scalp Distance Percentile ============')
show_percentile_metric(dist_percentile(1), 'Distance to Scalp (mm)', scalp_dist);
print(gcf, fullfile(params.report_dir, 'DistancePercentile.png'),'-dpng',['-r', '300']);

close all;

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
   
function show_percentile_metric(metric_percentile, ylabelname, metric)
    metric_percentile = metric_percentile * 100;  % Convert to percentage

    % Define labeled bounds and labels
    labeled_bounds = [0 5 10 15 20 50 100];
    %labels = {'Excellent', 'Very Good', 'Good', 'Acceptable', 'Poor', 'Bad'};
    label_centers = (labeled_bounds(1:end-1) + labeled_bounds(2:end)) / 2;
    if exist('metric', 'var')
        metric_sorted = sort(metric);
        labeled_bounds_val = zeros(1, length(labeled_bounds));
        for i = 1:length(labeled_bounds)
            idx = round(length(metric_sorted) * labeled_bounds(i) / 100);
            if idx == 0
                idx = 1;
            else
                idx = min(idx, length(metric_sorted));
            end
            labeled_bounds_val(i) = metric_sorted(idx);
        end
    end

    % Define fine bounds every 5%
    fine_bounds = 0:5:100;

    anchors = [
        0.2, 0.9, 0.1;   % dark green
        0.6, 1.0, 0.6;   % light green
        1.0, 1.0, 0.4;   % yellow
        1.0, 0.6, 0.2;   % orange
        1.0, 0.0, 0.0    % red
    ];
    
    % Interpolate to get full colormap
    num_bins = length(fine_bounds) - 1;
    num_anchors = size(anchors, 1);
    anchor_idx = round(linspace(1, num_bins, num_anchors));
    cmap = interp1(anchor_idx, anchors, 1:num_bins, 'linear');

    % Create figure
    width = 1; height = 4; dpi = 300;
    fig = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
        'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
        'Color', 'w','Visible', 'off');
    set(gca, 'Color', 'w');
    set(gca, 'Position', [0.5 0.05 0.9 0.9]);
    hold on;

    % Draw each 5% band
    for i = 1:num_bins
        y = [fine_bounds(i), fine_bounds(i+1)];
        c = cmap(i, :);
        fill([0 0.5 0.5 0], [y(1) y(1) y(2) y(2)], c, 'EdgeColor', 'none');
    end

    % Plot percentile marker
    plot([0, 0.5], [metric_percentile, metric_percentile], 'k-', 'LineWidth', 2);

    % Flip y-axis
    set(gca, 'YDir', 'reverse');

    % Y-axis settings
    yticks(labeled_bounds);
    ylim([0 100]);
    xlim([0 1]);
    xticks([]);
    ylabel(ylabelname, 'FontSize', 12, 'FontWeight', 'bold');
    % change ytick labels to labeled_bounds_val
    if exist('metric', 'var')
        labeled_bounds_val = round(labeled_bounds_val, 1);
        yticklabels(labeled_bounds_val);
    end

    % Add quality labels
    %for i = 1:length(labels)
    %    ypos = label_centers(i);
    %    text(0.22, ypos, labels{i}, 'VerticalAlignment', 'middle', ...
    %        'HorizontalAlignment', 'left', 'FontSize', 10, 'FontWeight', 'bold');
    %end

    set(gca, 'XColor', 'none');
    set(gca, 'Box', 'off');
    set(gca, 'TickDir', 'out');
    set(gca, 'YTickLabel', get(gca, 'YTickLabel'), ...
        'FontSize', 8, 'FontWeight', 'bold');
end


