function CBIG_TMS_report_brain_networks_ind_surf(lh_mesh,lh_labels,rh_mesh, rh_labels, colors, report_dir)
    % Ensure vertices are in N×3 format for PCA
    lh_vertices = lh_mesh.vertices; % Convert 3×N to N×3 if necessary
    lh_faces = lh_mesh.faces;
    % set the origin to the center of the mesh
    lh_vertices = lh_vertices - mean(lh_vertices, 1); % Center the mesh at the origin

   
    % assign color to labels
    lh_vertex_colors = zeros(size(lh_vertices, 1), 3);
    for i = 1:length(colors)
        lh_vertex_colors(lh_labels == i, :) = repmat(colors(i, :), sum(lh_labels == i), 1);
    end

    rh_vertices = rh_mesh.vertices; % Convert 3×N to N×3 if necessary
    rh_faces = rh_mesh.faces;
    rh_vertices = rh_vertices - mean(rh_vertices, 1); % Center the mesh at the origin
    % assign color to labels
    rh_vertex_colors = zeros(size(rh_vertices, 1), 3);
    for i = 1:length(colors)
        rh_vertex_colors(rh_labels == i, :) = repmat(colors(i, :), sum(rh_labels == i), 1);
    end

    % Plot the brain mesh in two different views
    width = 4.2;%7.5;   % in inches
    height = 3.3;%1.8;  % in inches
    dpi = 300;   % resolution
    gap = 0.05; 
    fig = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
                'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
                'Color', 'w', 'Visible', 'off');
    set(gca, 'Color', 'w');
    set(gca, 'Position', [0 0 1 1]);
    subplot(2, 2, 1);
    % left hemi lateral view
    draw_brain_with_angle(lh_faces, lh_vertices, lh_vertex_colors, [-90,0]);
    subplot(2, 2, 2);
    % right hemi lateral view
    draw_brain_with_angle(rh_faces, rh_vertices, rh_vertex_colors, [90,0]);
    subplot(2, 2, 3);
    % left hemi medial view
    draw_brain_with_angle(lh_faces, lh_vertices, lh_vertex_colors, [90,0]);

    subplot(2, 2, 4);
    % right hemi medial view
    draw_brain_with_angle(rh_faces, rh_vertices, rh_vertex_colors, [-90,0]);

    % Adjust subplot positions to create a fixed gap
    h = get(fig, 'Children');  % Get handles of all subplots

    % Calculate the total width and the width of each subplot including the gap
    %subplot_width = (width - 3 * gap) / 4;  % 3 gaps between 4 subplots
    %subplot_height = height;  % Keep the same height for all subplots
    subplot_width = (width - gap) / 2;
    subplot_height = (height - gap) / 2;

    % Manually set the positions for each subplot with the fixed gap
    set(h(2), 'Units', 'inches','Position', [0, 0, subplot_width, subplot_height]); % First subplot
    set(h(1), 'Units', 'inches','Position', [subplot_width + gap, 0, subplot_width, subplot_height]); % Second subplot
    set(h(4), 'Units', 'inches','Position', [0, subplot_height + gap, subplot_width, subplot_height]); % Third subplot
    set(h(3), 'Units', 'inches','Position', [subplot_width + gap, subplot_height + gap, subplot_width, subplot_height]); % Fourth subplot
    %set(h(4), 'Units', 'inches','Position', [0, 0, subplot_width, subplot_height]); % First subplot
    %set(h(3), 'Units', 'inches','Position', [subplot_width + gap, 0, subplot_width, subplot_height]); % Second subplot
    %set(h(2), 'Units', 'inches','Position', [2 * (subplot_width + gap), 0, subplot_width, subplot_height]); % Third subplot
    %set(h(1), 'Units', 'inches','Position', [3 * (subplot_width + gap), 0, subplot_width, subplot_height]); % Fourth subplot

    % Save the figure
    print(gcf, fullfile(report_dir, 'BrainNetworks.png'),'-dpng',['-r', '300']);


end

function draw_brain_with_angle(faces, vertices, vertex_colors, view_angle,light_angle)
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
    view(3);
    view(view_angle);  % Lateral view, where the z-axis is facing the viewer
    lighting phong;
    cl = camlight("headlight","infinite");
    camlight(cl,0,0);
    set(cl, 'Color', [0.6 0.6 0.6]);
    %camlight("right","local");

    material([0.6 0.8 0.2 10 1]);
    % Adjust axis labels and titles
    xlabel('X-axis');
    ylabel('Y-axis');
    zlabel('Z-axis');
end