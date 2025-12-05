function par_extend = CBIG_TMS_MSHBM_extract_networks(lh_labels, rh_labels, lh_FS_mesh, rh_FS_mesh, DLPFC, netids)

% par_extend = CBIG_TMS_MSHBM_extract_networks(lh_labels, rh_labels, lh_FS_mesh, rh_FS_mesh, DLPFC, netids)
%
% This function extracts the components of the MSHBM parcellation that are part of the networks specified by netids.
% It then extends the components to include the entire network or only the area overlapping with the DLPFC mask.
% 
% Inputs:
%   - lh_labels: vector of labels for the left hemisphere vertices
%   - rh_labels: vector of labels for the right hemisphere vertices
%   - lh_FS_mesh: left hemisphere surface mesh
%   - rh_FS_mesh: right hemisphere surface mesh
%   - DLPFC: structure containing the DLPFC mask
%   - netids: vector of network ids to be extracted
%
% Outputs:
%   - par_extend: structure containing the extended parcellation components
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

% extract Salience AB and DorsalAttention AB networks from MSHBM parcellation
lh_labels_new = zeros(size(lh_labels));
rh_labels_new = zeros(size(rh_labels));
for i = 1:length(netids)
    lh_labels_new(lh_labels == netids(i)) = 1;
    rh_labels_new(rh_labels == netids(i)) = 1;
end
lh_labels = lh_labels_new;
rh_labels = rh_labels_new;
[par_new.lh_labels,~] = CBIG_ArealMSHBM_find_components(lh_FS_mesh, lh_labels);
par_new.lh_labels(lh_labels == 0) = 0;
[par_new.rh_labels,~] = CBIG_ArealMSHBM_find_components(rh_FS_mesh, rh_labels);
par_new.rh_labels(rh_labels == 0) = 0;

par_overlap = par_new;
par_extend.lh_labels = zeros(size(par_new.lh_labels));
par_extend.rh_labels = zeros(size(par_new.rh_labels));
par_overlap.lh_labels(DLPFC.lh_DLPFC_fs == 0) = 0;
lh_overlap_components = unique(par_overlap.lh_labels(par_overlap.lh_labels ~= 0));
for lh_c = lh_overlap_components'
    % only consider the component with more than 10 vertices overlapping with DLPFC mask
    if sum(par_overlap.lh_labels == lh_c) > 10
        % find the component with more than 50% overlap with DLPFC mask and include the entire component
        if sum(par_overlap.lh_labels == lh_c)/sum(par_new.lh_labels == lh_c) > 0.5
            par_extend.lh_labels(par_new.lh_labels == lh_c) = 1;
        % otherwise, only include the component area overlapping with DLPFC mask
        elseif sum(par_overlap.lh_labels == lh_c)/sum(par_new.lh_labels == lh_c) > 0.1
            par_extend.lh_labels(par_new.lh_labels == lh_c & DLPFC.lh_DLPFC_fs' == 1) = 1;
        end
    end
end