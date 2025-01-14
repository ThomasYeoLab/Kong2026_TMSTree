function B1N_tms_FC_target(PREPROC_REST_DIR, RECON_ALL_DIR, MASK_DIR, BETsurf_DIR, ROI_out_dir, TMS_out_dir, reduce_mem_flag)

if nargin < 7
    reduce_mem_flag = 0;
else
    reduce_mem_flag = str2double(reduce_mem_flag);
end
    
% Check if CBIG_CODE_DIR is pointing to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.33.0-An2024_DeepResBat
CBIG_CODE_DIR = getenv('CBIG_CODE_DIR');
if isempty(CBIG_CODE_DIR)
    error('CBIG_CODE_DIR environment variable is not set. Please set it to the root directory of the CBIG toolbox.');
elseif contains(CBIG_CODE_DIR, 'CBIG-0.33.0-An2024_DeepResBat') == 0
    error('CBIG repo is not using the correct version: CBIG-0.33.0-An2024_DeepResBat');
end

% extract subname from BETsurf_DIR
[~, subname] = fileparts(BETsurf_DIR);

disp(['processing participant ' subname])

% specify input files
% check number of runs remained after censoring
BOLD_remain = fullfile(PREPROC_REST_DIR, 'logs', [subname '.bold']);

% if both runs survived, BOLD_remain will have two columns, first column is 001, second column is 002
% if only 001 surived, BOLD_remain will have one row 001
% if only 002 surived, BOLD_remain will have one row 002
% if none survived, BOLD_remain will be empty
% load BOLD_remain
fid = fopen(BOLD_remain);
BOLD_remain = textscan(fid, '%s');
fclose(fid);
if isempty(BOLD_remain{1})
    error('No BOLD runs survived after censoring. Please check the censoring logs.');
end
runtrainset = BOLD_remain{1};
params.subname = subname;
params.DLPFC_mask_file = fullfile(ROI_out_dir,['DLPFC_ROI_' subname '_T1.nii.gz']);
params.gmmask = fullfile(MASK_DIR, 'gm_mask.bin.nii.gz');
params.loosebrainmask = fullfile(MASK_DIR, 'loosebrainmask.bin.nii.gz');
params.refnii = fullfile(PREPROC_REST_DIR, 'vol','norm.nii.gz');
params.outskin_mesh_file = fullfile(BETsurf_DIR, 'orig_bet_outskin_mesh.nii.gz');
params.MSHBM_target_ROI = fullfile(TMS_out_dir, subname,'MSHBM_networks_ind_vol', 'target_ROI.nii.gz');
params.target_out_dir = fullfile(TMS_out_dir, subname, 'target_results', 'group_weight');
params.M1_out_dir = fullfile(TMS_out_dir, subname, 'M1_results', 'group_weight');
for nrun = 1:length(runtrainset)
    if reduce_mem_flag == 0
        params.seed_map_file{nrun} = fullfile(TMS_out_dir, subname, 'Ind_SGC_FC', 'group_weight', ['SGC_FC_group_weight_' runtrainset{nrun} '.nii.gz']);
    else
        params.seed_map_file{nrun} = fullfile(TMS_out_dir, subname, 'Ind_SGC_FC', 'group_weight', ['SGC_FC_group_weight_' runtrainset{nrun} '_T2toT1.nii.gz']);
    end
end
params.M1_target_ROI = fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', 'target_ROI.nii.gz');
params.lh_pial_surf = fullfile(RECON_ALL_DIR, 'surf','lh.pial');
params.reduce_mem_flag = reduce_mem_flag;

% identify M1 target
CBIG_TMS_M1_target_scalp(params);
% identify FC-guided DLPFC target
CBIG_TMS_MSHBM_target_scalp(params);
% report results
CBIG_TMS_report_results(params);

end