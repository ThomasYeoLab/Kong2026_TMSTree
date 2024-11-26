function B1N_tms_target_wrapper(groupname,subname,t,FD,DVARS)

    % Check if CBIG_CODE_DIR is pointing to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates
    CBIG_CODE_DIR = getenv('CBIG_CODE_DIR');
    disp(CBIG_CODE_DIR);
    if isempty(CBIG_CODE_DIR)
        error('CBIG_CODE_DIR environment variable is not set. Please set it to the root directory of the CBIG toolbox.');
    elseif strcmp(CBIG_CODE_DIR, '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates') == 0
        error('CBIG_CODE_DIR environment variable is not pointing to the right directory. Please set it to the root directory of the CBIG toolbox.');
    end
    % if FD and DVARS are not provided, use the default values
    if nargin < 4
        FD = '0.2';
        DVARS = '50';
    end

    RECON_ALL_DIR = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/Preproc/RECON_ALL/' subname '/' subname '_' t];
    PREPROC_REST_DIR = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/Preproc/PREPROC_REST/' subname '/' subname '_' t];
    MASK_DIR = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/Preproc/REST_masks/' subname '/' subname '_' t];
    ROI_out_dir = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/TMS_results/T1_data/ROIs/' subname '/' subname '_' t];
    FC_out_dir = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/TMS_results/T1_data/groupFC/' subname '/' subname '_' t];
    MSHBM_out_dir = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/TMS_results/MSHBM_parcellation/' subname '/' subname '_' t];
    gMSHBM_out_dir = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/TMS_results/gMSHBM_parcellation/' subname '/' subname '_' t];
    TMS_out_dir = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/TMS_results'];
    BETsurf_DIR = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/Preproc/BETsurf/' subname '/' subname '_' t];
    EPILL_DIR = ['/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/' groupname '/Raw/NIFTI_remove_pill/' subname '/' subname '_' t];
    
    %MNI ROIs
    DLPFC_MNI2mm = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/lib_data/group_data/MNI_ROIs/DLPFCsphere_bin.nii.gz';
    SGC_MNI2mm = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/lib_data/group_data/MNI_ROIs/SGCsphere_bin.nii.gz';
    
    %HCP SGC FC map
    SGC_FC_map = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/lib_data/group_data/SGC_FC_group/HCP_SGC_seed_map_group_average_mean.nii.gz';
    %Project MNI DLPFC SGC ROIs and group-average HCP SGC FC map to T1 space 
    B1N_CODE_DIR = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts';
    step1_cmd = [B1N_CODE_DIR '/targeting/CBIG_TMS_project_ROIs_and_group_SGC_FC_to_T1.sh'];
    cmd = ['sh ' step1_cmd ' -recon-all ' RECON_ALL_DIR ' -preproc-rest ' PREPROC_REST_DIR ' -mask ' MASK_DIR ' -roi-out ' ROI_out_dir ' -fc-out ' FC_out_dir ' -DLPFC-MNI2mm ' DLPFC_MNI2mm ' -SGC-MNI2mm ' SGC_MNI2mm ' -SGC-FC-map ' SGC_FC_map];
    system(cmd);


    % check number of runs remained after censoring
    BOLD_remain = fullfile(PREPROC_REST_DIR, 'logs', [subname '_' t '.bold']);

    % if both runs survived, BOLD_remain will have two rows, first row is 001, second run is 002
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
    
    % generate 400-ROI gMSHBM parcellation and 17-network MSHBM parcellation, extract relevant target ROIs
    B1N_tms_parcellation(PREPROC_REST_DIR, RECON_ALL_DIR, MSHBM_out_dir, gMSHBM_out_dir, TMS_out_dir, FD, DVARS)
     % generate individual SGC FC map for two runs
    for bld = 1:length(BOLD_remain{1})
        B1N_tms_generate_FC(PREPROC_REST_DIR, ROI_out_dir, FC_out_dir, TMS_out_dir, BOLD_remain{1}{bld}, FD, DVARS);
    end
    % identify M1 target location and FC-guided DLPFC TMS target
    B1N_tms_FC_target(PREPROC_REST_DIR, RECON_ALL_DIR, EPILL_DIR, MASK_DIR, BETsurf_DIR, ROI_out_dir, TMS_out_dir)
