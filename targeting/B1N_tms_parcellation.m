function B1N_tms_parcellation(PREPROC_REST_DIR, RECON_ALL_DIR, MSHBM_out_dir, gMSHBM_out_dir, TMS_out_dir, FD, DVARS)

% if FD and DVARS are not provided, use the default values
if nargin < 7
    FD = '0.2';
    DVARS = '50';
end

% Check if CBIG_CODE_DIR is pointing to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates
CBIG_CODE_DIR = getenv('CBIG_CODE_DIR');
if isempty(CBIG_CODE_DIR)
    error('CBIG_CODE_DIR environment variable is not set. Please set it to the root directory of the CBIG toolbox.');
elseif strcmp(CBIG_CODE_DIR, '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates') == 0
    error('CBIG_CODE_DIR environment variable is not pointing to the right directory. Please set it to the root directory of the CBIG toolbox.');
end

% extract subject name, which is the last folder in the path
[ANAT_DIR, subname] = fileparts(RECON_ALL_DIR);

% check number of runs remained after censoring
BOLD_remain = fullfile(PREPROC_REST_DIR, 'logs', [subname '.bold']);

% if both runs survived, BOLD_remain will have two columns, first column is 001, second soclumn is 002
% if only 001 surived, BOLD_remain will have one row 001
% if only 002 surived, BOLD_remain will have one row 002
% if none survived, BOLD_remain will be empty
% load BOLD_remain
fid = fopen(BOLD_remain);
BOLD_remain = textscan(fid, '%s');
fclose(fid);
if isempty(BOLD_remain{1})
    error('No BOLD runs survived after censoring. Please check the censoring logs.');
else
    params.subname = subname;
    params.project_dir = MSHBM_out_dir;
    params.anat_dir = ANAT_DIR;
    params.anat_id = subname;
    params.TMS_out_dir = TMS_out_dir;
    for bld = 1:length(BOLD_remain{1})
        params.censor_list{bld} = fullfile(PREPROC_REST_DIR, 'qc', [subname '_bld' BOLD_remain{1}{bld} '_FDRMS' FD '_DVARS' DVARS '_motion_outliers.txt']);
        params.lh_fMRI_list{bld} = fullfile(PREPROC_REST_DIR, 'surf', ['lh.' subname '_bld' BOLD_remain{1}{bld} '_rest_*_FDRMS' FD '_DVARS' DVARS '_bp_0.009_0.08_fs6_sm6.nii.gz']);
        params.rh_fMRI_list{bld} = fullfile(PREPROC_REST_DIR, 'surf', ['rh.' subname '_bld' BOLD_remain{1}{bld} '_rest_*_FDRMS' FD '_DVARS' DVARS '_bp_0.009_0.08_fs6_sm6.nii.gz']);
        params.lh_fMRI_list{bld} = dir(params.lh_fMRI_list{bld});
        params.lh_fMRI_list{bld} = fullfile(PREPROC_REST_DIR, 'surf', params.lh_fMRI_list{bld}.name);
        params.rh_fMRI_list{bld} = dir(params.rh_fMRI_list{bld});
        params.rh_fMRI_list{bld} = fullfile(PREPROC_REST_DIR, 'surf', params.rh_fMRI_list{bld}.name);
        
    end
    CBIG_TMS_MSHBM_parcellation_workflow(params);

    params.project_dir = gMSHBM_out_dir;
    CBIG_TMS_gMSHBM_parcellation_workflow(params);
end