function ind_mesh = CBIG_TMS_read_ind_surf_mesh(hemi, mesh_name, surf_type, subdir,label)
% Read the individual mesh (from FREESURFER) of normal control people.
% 
%   ind_mesh = CBIG_TMS_read_ind_surf_mesh(hemi, mesh_name, surf_type, subdir,label)
%   Input:
%       hemi        : 'lh' or 'rh'
%       mesh_name   : subject id
%       surf_type   : 'inflated', 'white', 'sphere'
%       label       : 'cortex', 'Yeo2011_7Networks_N1000.annot'
%   Output: 
%       ind_mesh    : aindividual mesh
% 
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

parms.SUBJECTS_DIR = fullfile(subdir);
parms.hemi = hemi;
parms.SUBJECT = mesh_name;
parms.read_surface = @MARS2_readSbjMesh;
parms.radius = 100;
parms.unfoldBool = 0;
parms.flipFacesBool = 1;
parms.surf_filename = 'sphere';
parms.metric_surf_filename = surf_type;
parms.data_filename_cell = {'sulc', 'curv'};

if(nargin == 5)
    if(strfind(label, 'annot'))
        parms.annot_filename = label;
    else
        parms.label_filename_cell = {label};
    end
end

ind_mesh = MARS2_readSbjMesh(parms);
ind_mesh.vertices = ind_mesh.metricVerts;

% Recompute vertexDistSq2Nbors and faceAreas
ind_mesh.vertexDistSq2Nbors = MARS_computeVertexDistSq2Nbors(int32(size(ind_mesh.vertexNbors, 1)), int32(size(ind_mesh.vertices, 2)), int32(ind_mesh.vertexNbors), single(ind_mesh.vertices));
ind_mesh.faceAreas = MARS_computeMeshFaceAreas(int32(size(ind_mesh.faces, 2)), int32(ind_mesh.faces), single(ind_mesh.vertices));
