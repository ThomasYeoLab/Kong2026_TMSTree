function [lh_mesh_rt, rh_mesh_rt, points_set_rt] = CBIG_TMS_reorient_mesh_standard_space(lh_mesh,rh_mesh, points_set)
    
    % transpose the mesh vertices and faces to ensure they are in 3×N format
    if size(lh_mesh.vertices, 1) ~= 3
        lh_mesh.vertices = lh_mesh.vertices';
    end
    if size(rh_mesh.vertices, 1) ~= 3
        rh_mesh.vertices = rh_mesh.vertices';
    end
    if size(lh_mesh.faces, 1) ~= 3
        lh_mesh.faces = lh_mesh.faces';
    end
    if size(rh_mesh.faces, 1) ~= 3
        rh_mesh.faces = rh_mesh.faces';
    end
    mesh = combine_meshes(lh_mesh,rh_mesh);
    % Step 1: Compute PCA to determine major axes
    coeff = pca(mesh.vertices');
    standard_axes = [1 0 0; 0 1 0; 0 0 1]; % Standard axes for orientation
    axis_match = zeros(1, 3);  % Store axis correspondence: 1 = X, 2 = Y, 3 = Z
    for i = 1:3
        % Compute dot product between PCA axis and each of the standard axes
        dot_prod = abs(coeff(:,i)' * standard_axes);  % Compare directionality
        % Find which standard axis it corresponds to by finding the max alignment
        [~, idx] = max(dot_prod);  % Find which axis (X, Y, or Z) it best aligns with
        axis_match(i) = idx;
    end
    for i = 1:3
        R(:, axis_match(i)) = coeff(:, i);
    end

    R_trans = standard_axes / R;
    trans_verts = (R_trans * mesh.vertices);
    mesh_new.vertices = trans_verts;
    mesh_new.faces = mesh.faces;

    % apply rotation to points_set
    points_set_rt = (R_trans * points_set')';

    % separate left and right hemispheres
    lh_mesh_reoriented_vertices = mesh_new.vertices(:, 1:size(lh_mesh.vertices, 2));
    rh_mesh_reoriented_vertices = mesh_new.vertices(:, size(lh_mesh.vertices, 2)+1:end);

    lh_mesh_rt.vertices = lh_mesh_reoriented_vertices';
    rh_mesh_rt.vertices = rh_mesh_reoriented_vertices';
    lh_mesh_rt.faces = lh_mesh.faces';
    rh_mesh_rt.faces = rh_mesh.faces';
    
end

function combined_mesh = combine_meshes(lh_mesh, rh_mesh)

    % Ensure that the vertices are in N×3 format
    lh_vertices = lh_mesh.vertices;  % 3×N matrix
    rh_vertices = rh_mesh.vertices;  % 3×M matrix
    lh_faces = lh_mesh.faces;        % 3×K matrix
    rh_faces = rh_mesh.faces;        % 3×L matrix

    % Reindex the right hemisphere faces (since the left hemisphere's
    % vertices are numbered from 1 to N, the right hemisphere faces
    % should start at N+1)
    rh_faces = rh_faces + size(lh_vertices, 2);  % Offset faces of right hemisphere

    % Combine the vertices and faces of both hemispheres
    combined_vertices = [lh_vertices, rh_vertices];  % Combine the vertices
    combined_faces = [lh_faces, rh_faces];            % Combine the faces

    % Create the combined mesh structure
    combined_mesh.vertices = combined_vertices;
    combined_mesh.faces = combined_faces;
end