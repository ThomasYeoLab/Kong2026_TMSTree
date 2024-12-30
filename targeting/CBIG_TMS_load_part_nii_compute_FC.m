function CBIG_TMS_load_part_nii_compute_FC(nii_file, SGC_weight_file, DLPFC_mask_file, output_file)

% CBIG_TMS_load_part_nii_compute_FC(nii_file, SGC_weight_file, DLPFC_mask_file, output_file)
%
% This function computes the functional connectivity of the input nii file
% with the SGC ROI. The SGC ROI is weighted by the SGC_weight_file. This function
% is designed to handle large nii files by loading the nii file in parts and
% computing the functional connectivity for each part. The final functional
% connectivity map is saved in the output_file. If the DLPFC_mask_file is
% not 'NONE', the DLPFC mask will be applied to the final functional
% connectivity map to keep only the DLPFC region.
%
% Inputs:
%   - nii_file: the input nii file
%   - SGC_weight_file: the SGC ROI weight file
%   - DLPFC_mask_file: the DLPFC mask file. If it is 'NONE', the DLPFC mask
%                      will not be applied.
%   - output_file: the output file
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license
if (~isdeployed)
    addpath('/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/Other_toolbox/NIfTI');
end
tic;
slice_len=10;    

nii_hdr = load_nii_hdr(nii_file);
slice_batch_total = ceil(nii_hdr.dime.dim(4)/slice_len);
disp(['slice batch total = ' num2str(slice_batch_total)])
disp(['slice batch size = ' num2str(slice_len)])
SGC_ROI = load_untouch_nii(SGC_weight_file);

curr_SGC_ts = zeros(slice_batch_total,nii_hdr.dime.dim(5));
for slice_batch = 1:slice_batch_total
    slice_start = slice_len * (slice_batch - 1) + 1;
    slice_end = slice_start + slice_len - 1;
    if(slice_end > nii_hdr.dime.dim(4))
        slice_end = nii_hdr.dime.dim(4);
    end
    disp(['curr slice batch = ' num2str(slice_batch)])
    nii=load_untouch_nii(nii_file,[],[],[],[],[],slice_start:slice_end);
    curr_SGC_ts(slice_batch,:) = nansum(nansum(nansum(nii.img.*SGC_ROI.img(:,:,slice_start:slice_end),1),2),3); 
end
curr_SGC_ts = nansum(curr_SGC_ts,1);
for slice = 1:nii_hdr.dime.dim(4)
    disp(['curr slice = ' num2str(slice)])
    nii=load_untouch_nii(nii_file,[],[],[],[],[],slice);
    curr_SGC_map(:,:,slice) = CBIG_TMS_compute_4D_corr(nii.img, curr_SGC_ts);
end
SGC_ROI.img = curr_SGC_map;
toc;
save_untouch_nii(SGC_ROI, [output_file '.nii.gz']);

if(~strcmp(DLPFC_mask_file, 'NONE'))
    disp('DLPFC mask is not NONE, applying DLPFC mask ...');
    DLPFC_mask = load_untouch_nii(DLPFC_mask_file);
    SGC_ROI.img = SGC_ROI.img.*DLPFC_mask.img;
    save_untouch_nii(SGC_ROI, [output_file '_DLPFC.nii.gz']);
end