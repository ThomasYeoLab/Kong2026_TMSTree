function CBIG_TMS_report_target_entry(params, lh_mesh, rh_mesh, target_info)

    [lh_target_labels, ~] = CBIG_read_annotation(fullfile(params.RECON_ALL_DIR, 'label', 'lh.MSHBM17net_SalDorsal.annot'));
    [rh_target_labels, ~] = CBIG_read_annotation(fullfile(params.RECON_ALL_DIR, 'label', 'rh.MSHBM17net_SalDorsal.annot'));
    lh_target_labels(lh_target_labels == 0) = 1;
    rh_target_labels(rh_target_labels == 0) = 1;

    [lh_M1_labels, ~] = CBIG_read_annotation(fullfile(params.RECON_ALL_DIR, 'label', 'lh.gMSHBM400ROI_M1.annot'));
    [rh_M1_labels, ~] = CBIG_read_annotation(fullfile(params.RECON_ALL_DIR, 'label', 'rh.gMSHBM400ROI_M1.annot'));
    lh_M1_labels(lh_M1_labels == 0) = 1;
    rh_M1_labels(rh_M1_labels == 0) = 1;

    % Ensure vertices are in N×3 format for PCA
    if size(lh_mesh.vertices, 1) == 3
        lh_mesh.vertices = lh_mesh.vertices';
    end
    if size(rh_mesh.vertices, 1) == 3
        rh_mesh.vertices = rh_mesh.vertices';
    end
    if size(lh_mesh.faces, 1) == 3
        lh_mesh.faces = lh_mesh.faces';
    end
    if size(rh_mesh.faces, 1) == 3
        rh_mesh.faces = rh_mesh.faces';
    end
    lh_vertices = lh_mesh.vertices; % Convert 3×N to N×3 if necessary
    lh_faces = lh_mesh.faces;
    % set the origin to the center of the mesh
    %lh_vertices = lh_vertices - mean(lh_vertices, 1); % Center the mesh at the origin
    % highlight_networks 1 5 9 15
    %netids = [1,5,9,15] + 1;
    %pale_factor = 0.7;
    %pale_colors = (1-pale_factor) * colors + pale_factor * [1, 1, 1];
    %pale_colors = zeros(size(colors)) + 0.7;
    %pale_colors(netids, :) = colors(netids, :);
    %colors = pale_colors;
    colors = [1 1 1; 0.4,0.4,0.4; 0.8,0.4,0.4];
    lh_labels = ones(size(lh_target_labels));
    rh_labels = ones(size(rh_target_labels));
    lh_labels(lh_target_labels > 1) = 2;
    rh_labels(rh_target_labels > 1) = 2;
    lh_labels(lh_M1_labels > 1) = 3;
    rh_labels(rh_M1_labels > 1) = 3;

    % assign color to labels
    lh_vertex_colors = zeros(size(lh_vertices, 1), 3);
    for i = 1:size(colors,1)
        lh_vertex_colors(lh_labels == i, :) = repmat(colors(i, :), sum(lh_labels == i), 1);
    end

    rh_vertices = rh_mesh.vertices; % Convert 3×N to N×3 if necessary
    rh_faces = rh_mesh.faces;
    %rh_vertices = rh_vertices - mean(rh_vertices, 1); % Center the mesh at the origin
    % assign color to labels
    rh_vertex_colors = zeros(size(rh_vertices, 1), 3);
    for i = 1:size(colors,1)
        rh_vertex_colors(rh_labels == i, :) = repmat(colors(i, :), sum(rh_labels == i), 1);
    end

    % Plot the brain mesh in two different views
    width = 4;   % in inches
    height = 4;  % in inches
    dpi = 300;   % resolution
    fig = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
                'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
                'Color', 'w');
    set(gca, 'Color', 'w');
    set(gca, 'Position', [0 -0.05 1 1]);
    % left hemi lateral view
    draw_brain_with_angle(lh_faces, lh_vertices, lh_vertex_colors, [-120,20], target_info);
    % Save the figure
    print(gcf, fullfile(params.report_dir, 'BrainTargets.png'),'-dpng',['-r', '300']);

    % draw best target
    best_target_info.target_centroid_ras_rt = target_info.target_centroid_ras_rt(1,:);
    best_target_info.scalp_target_entry_rt = target_info.scalp_target_entry_rt(1,:);
    best_target_info.M1_centroid_ras_rt = target_info.M1_centroid_ras_rt(1,:);
    best_target_info.scalp_M1_entry_rt = target_info.scalp_M1_entry_rt(1,:);
    best_target_info.target_centroid_ras = target_info.target_centroid_ras(1,:);
    best_target_info.scalp_target_entry = target_info.scalp_target_entry(1,:);
    best_target_info.M1_centroid_ras = target_info.M1_centroid_ras(1,:);
    best_target_info.scalp_M1_entry = target_info.scalp_M1_entry(1,:);
    
    % Plot the brain mesh in two different views
    width = 4;   % in inches
    height = 4;  % in inches
    dpi = 300;   % resolution
    fig = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
                'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
                'Color', 'w');
    set(gca, 'Color', 'w');
    set(gca, 'Position', [0 -0.05 1 1]);
    
    draw_brain_with_angle(lh_faces, lh_vertices, lh_vertex_colors, [-120,20], best_target_info);
    % Save the figure
    print(gcf, fullfile(params.report_dir, 'BrainTargetsBest.png'),'-dpng',['-r', '300']);
    
end

function draw_brain_with_angle(faces, vertices, vertex_colors, view_angle, target_info)
    %target_info.M1_centroid_ras_rt = tk_points_set_rt(1:size(M1_centroid_ras,1),:);
    %target_info.scalp_M1_entry_rt = tk_points_set_rt(size(M1_centroid_ras,1)+1:size(M1_centroid_ras,1)*2,:);
    %target_info.target_centroid_ras_rt = tk_points_set_rt(size(M1_centroid_ras,1)*2+1,:);
    %target_info.scalp_target_entry_rt = tk_points_set_rt(size(M1_centroid_ras,1)*2+2,:);
    % pale vertex colors
    %pale_factor = 0.4;
    %pale_vertex_colors = (1-pale_factor) * vertex_colors + pale_factor * [1, 1, 1];
    % Make the brain mesh transparent by setting 'FaceAlpha' to a value < 1
    p=patch('Faces', faces,...
            'Vertices', vertices,...
            'FaceVertexCData', vertex_colors,...
            'FaceColor', 'interp', ...
            'EdgeColor', 'none',...
            'FaceAlpha', 1);  % Adjust 'FaceAlpha' for transparency
    
    axis tight;
    axis equal;
    axis off;
    
    hold on;
    radius = 3;
    % create gradient color for [1,0,0] for num_targets
    num_targets = size(target_info.target_centroid_ras_rt,1);
    target_color = [1 0 0];
    point_color_target = [
        243 46 0;
        234 98 0;
        246 226 0;
    ]./255;
    % create gradient color for [0,0,1] for num_M1
    num_M1 = size(target_info.M1_centroid_ras_rt,1);
    M1_color = [0 0 1];
    point_color_M1 = [
        78 197 218;
        55 135 223;
        67 79 180;
    ]./255;
    target_M1 = target_info.M1_centroid_ras;
    entry_M1 = target_info.scalp_M1_entry_rt;
    M1legend_colors = [];
    M1legend_labels = {};
    for pt_e = 1:size(entry_M1,1)
        curr_entry = entry_M1(pt_e,:);
        curr_target = target_M1(pt_e,:);
        [Xs, Ys, Zs] = sphere(20);
        s = surf(radius*Xs + curr_entry(1), radius*Ys + curr_entry(2), radius*Zs + curr_entry(3));
        set(s, 'FaceColor', point_color_M1(pt_e,:), 'EdgeColor', 'none', 'FaceAlpha', 1);
        M1legend_colors = [M1legend_colors; point_color_M1(pt_e,:)];
        % legend label = M1-1 (x y z), where x y z are the coordinates with 1 digit
        if(size(entry_M1,1) ==  1)
            %M1legend_labels = [{['\bfM1:\rm ' num2str(curr_target(1), '%.1f') ', ' num2str(curr_target(2), '%.1f') ', ' num2str(curr_target(3), '%.1f')]}];
            M1legend_labels = [{'\bfM1\rm'}];
        else   
            M1legend_labels = [M1legend_labels; {['\bfM1-' num2str(pt_e) '\rm']}];
        end
    end
    target = target_info.target_centroid_ras;
    entry_target = target_info.scalp_target_entry_rt;
    targetlegend_colors = [];
    targetlegend_labels = {};
    for pt_e = 1:size(entry_target,1)
        curr_entry = entry_target(pt_e,:);
        curr_target = target(pt_e,:);
        [Xs, Ys, Zs] = sphere(25);
        s = surf(radius*Xs + curr_entry(1), radius*Ys + curr_entry(2), radius*Zs + curr_entry(3));
        set(s, 'FaceColor', point_color_target(pt_e,:), 'EdgeColor', 'none', 'FaceAlpha', 1);
        targetlegend_colors = [targetlegend_colors; point_color_target(pt_e,:)];
        if (size(entry_target,1) ==  1)
            targetlegend_labels = [{'\bfTarget\rm'}];
        else
            targetlegend_labels = [targetlegend_labels; {['\bfTarget-' num2str(pt_e) '\rm']}];
        end
    end
    target_all = [target_info.target_centroid_ras_rt; target_info.M1_centroid_ras_rt];
    entry_all = [target_info.scalp_target_entry_rt; target_info.scalp_M1_entry_rt];    
    for pt = 1:size(target_all,1)
        draw_cylinder_between_points(target_all(pt,:), entry_all(pt,:), 1, [0,0,0]);
    end
    view(3);
    view(view_angle);  % Lateral view, where the z-axis is facing the viewer
    lighting phong;
    cl = camlight("headlight","infinite");
    camlight(cl,0,0);
    set(cl, 'Color', [0.6 0.6 0.6]);
    %camlight("right","local");

    material([0.6 0.8 0.2 10 1]);

    draw_custom_legend([0.05 0.95], M1legend_colors, M1legend_labels);
    draw_custom_legend([0.5 0.95], targetlegend_colors, targetlegend_labels);
end

function draw_cylinder_between_points(p1, p2, radius, color)
    % Compute vector and length
    v = p2 - p1;
    height = norm(v);
    
    % Create cylinder along Z axis
    [X, Y, Z] = cylinder(radius, 30);
    Z = Z * height;

    % Create rotation matrix to align Z-axis to vector v
    v = v / norm(v);
    z_axis = [0, 0, 1];
    rot_axis = cross(z_axis, v);
    angle = acos(dot(z_axis, v));

    if norm(rot_axis) < 1e-6
        R = eye(3);  % No rotation needed
    else
        rot_axis = rot_axis / norm(rot_axis);
        R = axang2rotm([rot_axis, angle]);  % Axis-angle to rotation matrix
    end

    % Apply rotation
    sz = size(X);
    pts = [X(:), Y(:), Z(:)]';
    rotated_pts = R * pts;
    X = reshape(rotated_pts(1, :), sz) + p1(1);
    Y = reshape(rotated_pts(2, :), sz) + p1(2);
    Z = reshape(rotated_pts(3, :), sz) + p1(3);

    % Draw the cylinder
    surf(X, Y, Z, 'FaceColor', color, 'EdgeColor', 'none', 'FaceAlpha', 1);
end

function draw_custom_legend(position, legend_colors, legend_labels)
    % Draw a custom legend using colored circles and labels.
    %
    % Inputs:
    %   position       - [x, y] normalized figure coordinates (top-left corner of legend)
    %   legend_colors  - Nx3 matrix of RGB colors (one row per item)
    %   legend_labels  - Nx1 cell array of label strings
    
        % Parameters
        dy = 0.05;               % Vertical spacing
        circle_w = 0.03;        % Width of the circle (normalized units)
        circle_h = 0.03;        % Height of the circle (normalized units)
        text_dx = 0.02;          % Horizontal spacing between circle and text
        text_w = 0.5;           % Width of the text box
        text_h = 0.03;           % Height of the text box

        % Start position
        start_x = position(1);
        start_y = position(2);
    
        % Draw each entry
        for i = 1:length(legend_labels)
            % Y position for this entry
            y_pos = start_y - (i-1)*dy;
    
            % Draw colored circle (ellipse)
            annotation('ellipse', ...
                [start_x, y_pos, circle_w, circle_h], ...
                'FaceColor', legend_colors(i,:), ...
                'EdgeColor', 'k', 'LineWidth', 1.5);
    
            % Draw text
            annotation('textbox', ...
                [start_x + text_dx, y_pos, text_w, text_h], ...
                'String', legend_labels{i}, ...
                'EdgeColor', 'none', ...
                'HorizontalAlignment', 'left', ...
                'VerticalAlignment', 'middle', ...
                'FontSize', 9);
        end
    end