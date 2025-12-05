function CBIG_TMS_identify_target_with_entry(params)

% CBIG_TMS_identify_target_with_entry(params)
%
% This function identifies the target point for TMS based on the BeamF3 entry point
% and the closest vertex on the pial surface.
%
% Input:
%   params: structure with the following fields:
%       lh_pial_surf: path to the left hemisphere pial surface
%       refnii: path to the reference nifti file .norm.nii.gz
%       BeamF3_entry_file: path to the BeamF3 entry point
%       BeamF3_output_file: path to the output file
%
% Output:
%   Entry: 3x1 vector with the BeamF3 entry point in RAS coordinates
%   Target: 3x1 vector with the BeamF3 target point in RAS coordinates
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

[verts,~] = read_surf(params.lh_pial_surf);
vertsras = CBIG_TMS_convert_tkras2ras(verts,params.refnii);
curr_entry_ras = load(params.BeamF3_entry_file);

num_ras = size(curr_entry_ras,1);
minvert_all=[];
for i = 1:num_ras
    distverts = sqrt(sum((vertsras - curr_entry_ras(i,:)).^2,2));
    [mindist, minvert] = min(distverts);
    % if minvert exists in minvert_all, find the next closest vertex
    while ismember(minvert,minvert_all)
        distverts(minvert) = inf;
        [mindist, minvert] = min(distverts);
    end
    minvert_all(i) = minvert;
    curr_target_ras(i,:) = vertsras(minvert,:);
end
Entry = curr_entry_ras;
Target = curr_target_ras;
% if directory does not exist, create it
% extract the directory from the output file
[outputdir,~,~] = fileparts(params.BeamF3_output_file);
if ~exist(outputdir,'dir')
    mkdir(outputdir);
end
save(params.BeamF3_output_file,'Entry','Target'); 
    