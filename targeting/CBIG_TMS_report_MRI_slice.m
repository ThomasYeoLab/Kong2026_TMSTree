function CBIG_TMS_report_MRI_slice(params, M1_T, target_T)

    orig_nii = MRIread(params.orig_mri_file);
    boundary = MRIread(params.outskin_mesh_file);
   
    % load M1 results, read ras coordinates row by row
    for i = 1:size(M1_T, 1)
        M1_centroid_ras(i, :) = [M1_T.x(i), M1_T.y(i), M1_T.z(i)];
    end
    % convert ras to vox
    M1_centroid_vox = round(CBIG_ConvertRas2Vox(M1_centroid_ras', orig_nii.vox2ras)');
    
    M1_centroid_mat = [M1_centroid_vox(:, 2)+1, M1_centroid_vox(:, 1)+1, M1_centroid_vox(:, 3)+1];
    % check number of targets
    num_M1 = size(M1_centroid_mat, 1);
    % create a 1xnum_M1 figure
    width = 7.5;   % in inches
    height = 2.9;  % in inches
    dpi = 300;   % resolution
    gap = 0.05;
    fig_M1 = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
                'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
                'Color', 'w', 'Visible', 'off');
    % set the figure background color to gray
    set(gcf, 'Color', [0.9,0.9,0.9]);
%    set(gca, 'Color', 'w');
    set(gca, 'Position', [0 0 1 1]);
    red_color = [180,68,70]./255;
    % create subplots
    for i = 1:3
        subplot(1, 3, i);
        % if there are less than 3 targets, skip the rest
        if i <= num_M1
            
            % draw the slice
            x_pos = M1_centroid_mat(i, 1);
            y_pos = M1_centroid_mat(i, 2);
            z_pos = M1_centroid_mat(i, 3);
            draw_slice(orig_nii, boundary, x_pos, y_pos, z_pos);
            % the first title is red
            % use predefined red color: 
            if i == 1
                title({...
                    'X            Y            Z', ...
                    sprintf('%6.2f     %6.2f     %6.2f', M1_centroid_ras(i, 1), M1_centroid_ras(i, 2), M1_centroid_ras(i, 3))...
                        }, 'Color', red_color);
            else
                title({...
                    'X            Y            Z', ...
                    sprintf('%6.2f     %6.2f     %6.2f', M1_centroid_ras(i, 1), M1_centroid_ras(i, 2), M1_centroid_ras(i, 3))...
                        });
            end
        end
        axis off;
    end
 
    % Adjust subplot positions to create a fixed gap
    h = get(fig_M1, 'Children');  % Get handles of all subplots

    % Calculate the total width and the width of each subplot including the gap
    subplot_width = (width - 2 * gap) / 3;  % 3 gaps between 3 subplots
    subplot_height = height - 0.5;  % Keep the same height for all subplots

    % Manually set the positions for each subplot with the fixed gap
    set(h(3), 'Units', 'inches','Position', [0, 0, subplot_width, subplot_height]); % First subplot
    set(h(2), 'Units', 'inches','Position', [subplot_width + gap, 0, subplot_width, subplot_height]); % Second subplot
    set(h(1), 'Units', 'inches','Position', [2 * (subplot_width + gap), 0, subplot_width, subplot_height]); % Third subplot

    annotation('rectangle', [0 0 1 1], 'Color', 'k', 'LineWidth', 3);
    print(gcf, fullfile(params.report_dir, 'M1_MRIslices.png'),'-dpng',['-r', '300']);

    % load target results, read ras coordinates row by row
    for i = 1:size(target_T, 1)
        target_centroid_ras(i, :) = [target_T.x(i), target_T.y(i), target_T.z(i)];
    end
    % convert ras to vox
    target_centroid_vox = round(CBIG_ConvertRas2Vox(target_centroid_ras', orig_nii.vox2ras)');
    target_centroid_mat = [target_centroid_vox(:, 2)+1, target_centroid_vox(:, 1)+1, target_centroid_vox(:, 3)+1];

    % check number of targets
    num_target = size(target_centroid_mat, 1);
    width = 7.5;   % in inches
    height = 3.6; 
    % create a 1xnum_target figure
    fig_target = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
                'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
                'Color', 'w', 'Visible', 'off');
    set(gcf, 'Color', [0.9,0.9,0.9]);
    % create subplots
    for i = 1:3
        subplot(1, 3, i);
        % if there are less than 3 targets, skip the rest
        if i <= num_target
            
            % draw the slice
            x_pos = target_centroid_mat(i, 1);
            y_pos = target_centroid_mat(i, 2);
            z_pos = target_centroid_mat(i, 3);
            draw_slice(orig_nii, boundary, x_pos, y_pos, z_pos);
            % the first title is red
            % use predefined red color: 
            if i == 1
                title({...
                    'X            Y            Z', ...
                    sprintf('%6.2f     %6.2f     %6.2f', target_centroid_ras(i, 1), target_centroid_ras(i, 2), target_centroid_ras(i, 3)),...
                    '---------------------------------------', ...
                    sprintf('Distance to Scalp: %4.2f', target_T.distance_to_scalp(i)),...
                    sprintf('Distance to M1: %4.2f', target_T.distance_to_M1(i)),...
                    sprintf('RMT correction: %2.0f', target_T.add_MT(i))...
                        }, 'Color', red_color);
            else
                title({...
                    'X            Y            Z', ...
                    sprintf('%6.2f     %6.2f     %6.2f', target_centroid_ras(i, 1), target_centroid_ras(i, 2), target_centroid_ras(i, 3)),...
                    '---------------------------------------', ...
                    sprintf('Distance to Scalp: %4.2f', target_T.distance_to_scalp(i)),...
                    sprintf('Distance to M1: %4.2f', target_T.distance_to_M1(i)),...
                    sprintf('RMT correction: %2.0f', target_T.add_MT(i))...
                        });
            end
        end
        axis off;
    end
    
    % Adjust subplot positions to create a fixed gap
    h = get(fig_target, 'Children');  % Get handles of all subplots
    % Manually set the positions for each subplot with the fixed gap
    set(h(3), 'Units', 'inches','Position', [0, 0, subplot_width, subplot_height]); % First subplot
    set(h(2), 'Units', 'inches','Position', [subplot_width + gap, 0, subplot_width, subplot_height]); % Second subplot
    set(h(1), 'Units', 'inches','Position', [2 * (subplot_width + gap), 0, subplot_width, subplot_height]); % Third subplot
    annotation('rectangle', [0 0 1 1], 'Color', 'k', 'LineWidth', 3);
    print(gcf, fullfile(params.report_dir, 'Target_MRIslices.png'),'-dpng',['-r', '300'])


end

function draw_slice(orig_nii, boundary, x_pos, y_pos, z_pos)
    slice = squeeze(orig_nii.vol(:,y_pos,:));
    % Get slice size
    [x_size, z_size] = size(slice);
    imagesc(slice);
    colormap gray;
    axis image off;
    axis equal;
    hold on;
    boundary_slice = squeeze(boundary.vol(:,y_pos,:));
    % mask the boundary slice
    boundary_slice(x_pos:end, :) = 0;
    %boundary_slice(:, 1:z_pos) = 0;
    h = imagesc(boundary_slice);
    colormap(gca, gray);
    set(h, 'AlphaData', 0.5 * (boundary_slice > 0));
    set(h, 'CData', cat(3, ones(size(boundary_slice))*1, zeros(size(boundary_slice)), zeros(size(boundary_slice))));
    
    line([1, z_size],[x_pos, x_pos], 'Color', 'g', 'LineWidth', 1);
    line([z_pos, z_pos],[1, x_size], 'Color', 'g', 'LineWidth', 1);
    hold off;
end
    
    
