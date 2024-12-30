function CBIG_TMS_gMSHBM_parcellation_workflow(params)

% CBIG_TMS_gMSHBM_parcellation_workflow(params)
%
% This function generates the 400-ROI gMSHBM parcellation for a given subject.
% The parcellation is projected to the individual T1 space. Relevant ROIs of
% M1 are extracted and saved as target_ROI.nii.gz, which will be used to identify
% the M1 target region for TMS stimulation.
%
% Inputs:
%   params.TMS_out_dir:
%       The directory to save the TMS results
%   params.subname:
%       The subject name
%   params.gMSHBM_parcellation_flag:
%       1: generate gMSHBM parcellation (Default)
%       0: use pre-generated gMSHBM parcellation
%   params.gMSHBM_parcellation_file:
%       The file containing the pre-generated gMSHBM parcellation.
%       If gMSHBM_parcellation_flag is 1, this field is not necessary.
%   params.lh_fMRI_list:
%       The list of fMRI files for the left hemisphere for data in fsaverage6.
%       The list of fMRI files for both hemisphere for data in fs_LR_32k.
%       If gMSHBM_parcellation_flag is 0, this field is not necessary.
%   params.rh_fMRI_list: (no need if the data is in fs_LR_32k)
%       The list of fMRI files for the right hemisphere for data in fsaverage6.
%       If gMSHBM_parcellation_flag is 0, this field is not necessary.
%   params.censor_list:
%       The list of censor files
%       If gMSHBM_parcellation_flag is 0, this field is not necessary.
%   params.project_dir:
%       The directory to save the gMSHBM parcellation.
%       If gMSHBM_parcellation_flag is 0, this field is not necessary.
%   params.MNI_flag:
%       1: project the parcellation to MNI space instead of individual T1 space
%       0: project the parcellation to individual T1 space (Default)
%   params.anat_dir:
%       The parent directory of the recon-all results
%       If MNI_flag is 1, this field is not necessary.
%   params.anat_id:
%       The subject name in the recon-all results. The recon-all results are saved in
%       anat_dir/anat_id. If not specified, subname is used as default.
%   params.target_mesh:
%       'fsaverage' or 'fs_LR_32k'. The target mesh for the parcellation. Default is fsaverage6.
%   params.parcellation_name:
%       The name of the parcellation. Default is gMSHBM400ROI.
%   params.ROIid:
%       The ROI id of the M1 target region. Default is 149.
%   params.ROIname:
%       The name of the M1 target region. Default is M1.
%
% Output:
%   The parameters are saved in TMS_out_dir/params/subname/gMSHBM_parcellation_workflow_params.mat
%   The M1 target ROI results are saved in TMS_out_dir/MSHBM_400ROI_ind_vol/subname
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license


CBIG_CODE_DIR = getenv('CBIG_CODE_DIR');
if (~isdeployed)
    addpath(genpath(fullfile(CBIG_CODE_DIR,'stable_projects','brain_parcellation','Kong2019_MSHBM')));
    addpath(genpath(fullfile(CBIG_CODE_DIR,'stable_projects','brain_parcellation','Kong2022_ArealMSHBM')));
end
%% check input
% check if all the necessary fields are specified
if(~isfield(params,'TMS_out_dir'))
    error('TMS_out_dir is not specified')
else
    TMS_out_dir = params.TMS_out_dir;
end
if(~isfield(params,'subname'))
    error('subname is not specified')
else
    subname = params.subname;
end

if(~isfield(params,'gMSHBM_parcellation_flag'))
    params.gMSHBM_parcellation_flag = 1;
end
if(~isfield(params,'MNI_flag'))
    params.MNI_flag = 0;
end
if(params.gMSHBM_parcellation_flag == 0)
    if(~isfield(params,'gMSHBM_parcellation_file'))
        error('gMSHBM_parcellation_file is not specified')
    end
end
if(params.gMSHBM_parcellation_flag == 1)
    if(~isfield(params,'lh_fMRI_list'))
        error('lh_fMRI_list is not specified')
    end
    if(~isfield(params,'censor_list'))
        error('censor_list is not specified')
    end
    if(~isfield(params,'project_dir'))
        error('project_dir is not specified')
    end
    
end
if(params.MNI_flag == 0)
    if(~isfield(params,'anat_dir'))
        error('anat_dir is not specified')
    else
        anat_dir = params.anat_dir;
    end
    if(~isfield(params,'anat_id'))
        anat_id = params.subname;
        disp('anat_id is not specified. Using subname as default')
    else
        anat_id = params.anat_id;
    end
end

% set default parameters if not specified
if(~isfield(params,'target_mesh'))
    target_mesh = 'fsaverage6';
    disp('target mesh is not specified. Using fsaverage6 as default')
else
    target_mesh = params.target_mesh;
end
if(~isfield(params, 'parcellation_name'))
    parcellation_name = 'gMSHBM400ROI';
else
    parcellation_name = params.parcellation_name;
end
if(~isfield(params,'ROIid'))
    ROIid = 149;
    disp('ROIid is not specified. Using 149 as default.')
else
    ROIid = params.ROIid;
end
if(~isfield(params,'ROIname'))
    ROIname = 'M1';
else
    ROIname = params.ROIname;
end

% save params to replicate results
if ~exist(fullfile(TMS_out_dir, subname, 'params'), 'dir')
    mkdir(fullfile(TMS_out_dir, subname, 'params'));
end
save(fullfile(TMS_out_dir, subname, 'params', 'gMSHBM_parcellation_workflow_params.mat'), 'params');

mkdir(fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol'));

if(params.gMSHBM_parcellation_flag == 1)
    [lh_labels, rh_labels] = CBIG_ArealMSHBM_parcellation_single_subject(params);
else
    disp(['loading parcellation for ' subname])
    load(params.gMSHBM_parcellation_file);
end

rng(1,'twister');
% color is for visualization purpose. It has to be the same across subjects
ct.colors = round(255*rand(401,3));

if(strcmp(target_mesh, 'fs_LR_32k'))
    disp(['projecting parcellation from fs_LR_32k to fsaverage for ' subname])
    [lh_labels, rh_labels] = CBIG_project_fsLR2fsaverage(lh_labels, rh_labels,'fs_LR_32k','label',fullfile(TMS_out_dir, 'tmp_par'),'20170508');
    lh_FS_mesh = CBIG_ReadNCAvgMesh('lh', 'fsaverage', 'sphere', 'cortex');
    rh_FS_mesh = CBIG_ReadNCAvgMesh('rh', 'fsaverage', 'sphere', 'cortex');
else
    lh_FS_mesh = CBIG_ReadNCAvgMesh('lh', target_mesh, 'sphere', 'cortex');
    rh_FS_mesh = CBIG_ReadNCAvgMesh('rh', target_mesh, 'sphere', 'cortex');
end

if(params.MNI_flag == 1)
            
    par = extract_ROI(lh_FS_mesh, rh_FS_mesh, lh_labels, rh_labels, ROIid);
    save(fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', 'target_ROI_surf.mat'), 'par');

    disp(['projecting parcellation to MNI for ' subname])
    output = CBIG_Projectfsaverage2MNI_Ants(par.lh_labels, par.rh_labels,'nearest');

    MSHBM_MNI1mm_file = fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', [parcellation_name '_M1_MNI1mm.nii.gz']);
    MSHBM_MNI2mm_file = fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', [parcellation_name '_M1_MNI2mm.nii.gz']);
    MRIwrite(output, MSHBM_MNI1mm_file);

    disp(['resampling parcellation to MNI2mm for ' subname])
    MNItemplates_dir = fullfile(getenv('CBIG_CODE_DIR'), 'data', 'templates', 'volume', 'FSL5.0.8_MNI_templates');
    system(['mri_vol2vol --targ ', fullfile(MNItemplates_dir, 'MNI152_T1_2mm_brain.nii.gz'), ...
        ' --regheader --mov ', MSHBM_MNI1mm_file,' --o ', MSHBM_MNI2mm_file]);

    MSHBM = MRIread(MSHBM_MNI2mm_file);
    MNI_gmmask = fullfile(CBIG_CODE_DIR,'data','templates','volume','FSL_MNI152_masks','GM_Mask_MNI1mm_MNI2mm_91x109x91.nii.gz');
    gm_mask = MRIread(MNI_gmmask);

    MSHBM.vol(gm_mask.vol == 0) = 0;
    MRIwrite(MSHBM, fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', 'target_ROI.nii.gz'));
else

    %% project parcellation to T1
    disp(['projecting parcellation to T1 for ' subname])
    % project to individual surface

    lh_sess_mesh = CBIG_TMS_read_ind_surf_mesh('lh', anat_id, 'sphere.reg', anat_dir);
    rh_sess_mesh = CBIG_TMS_read_ind_surf_mesh('rh', anat_id, 'sphere.reg', anat_dir);

    lh_data_ind = MARS_NNInterpolate_kdTree(lh_sess_mesh.vertices, lh_FS_mesh, lh_labels');
    rh_data_ind = MARS_NNInterpolate_kdTree(rh_sess_mesh.vertices, rh_FS_mesh, rh_labels');

    lh_filename = fullfile(anat_dir, anat_id, 'label', ['lh.' parcellation_name '.annot']);
    rh_filename = fullfile(anat_dir, anat_id, 'label', ['rh.' parcellation_name '.annot']);
    CBIG_TMS_create_annot(lh_data_ind',rh_data_ind',ct.colors,lh_filename,rh_filename);

    % project individual surface to individual volume
    system(['export SUBJECTS_DIR=' anat_dir '; mri_aparc2aseg --s ' anat_id ' --o ' TMS_out_dir '/' subname '/MSHBM_400ROI_ind_vol/' parcellation_name  '_' subname '_T1.nii.gz --annot ' parcellation_name]);

    %% extract relevant networks in DLPFC
    par = extract_ROI(lh_FS_mesh, rh_FS_mesh, lh_labels, rh_labels, ROIid);
    
    save(fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', 'target_ROI_fs.mat'), 'par');

    % project to individual surface
    lh_data_ind_net = MARS_NNInterpolate_kdTree(lh_sess_mesh.vertices, lh_FS_mesh, par.lh_labels');
    rh_data_ind_net = MARS_NNInterpolate_kdTree(rh_sess_mesh.vertices, rh_FS_mesh, par.rh_labels');

    lh_filename = fullfile(anat_dir, anat_id, 'label',['lh.' parcellation_name '_' ROIname '.annot']);
    rh_filename = fullfile(anat_dir, anat_id, 'label',['rh.' parcellation_name '_' ROIname '.annot']);
    CBIG_TMS_create_annot(lh_data_ind_net',rh_data_ind_net',ct.colors,lh_filename,rh_filename);

    % project individual surface to individual volume
    system(['export SUBJECTS_DIR=' anat_dir '; mri_aparc2aseg --s ' anat_id ' --o ' TMS_out_dir '/' subname '/MSHBM_400ROI_ind_vol/' parcellation_name '_' ROIname '_' subname '_T1.nii.gz --annot ' parcellation_name '_' ROIname]);

    %% binarize the parcellation file. Only relevant network components within DLPFC are kept as 1
    MSHBM_file = fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', [parcellation_name '_' ROIname '_' subname '_T1.nii.gz']);
    MSHBM = MRIread(MSHBM_file);
    MSHBM.vol(MSHBM.vol <= 400) = 0; 
    MSHBM.vol(MSHBM.vol >= 2000) = 0;

    MRIwrite(MSHBM, fullfile(TMS_out_dir, subname, 'MSHBM_400ROI_ind_vol', 'target_ROI.nii.gz'));
end

end

function par = extract_ROI(lh_FS_mesh, rh_FS_mesh, lh_labels, rh_labels, ROIid)

par.lh_labels = zeros(size(lh_labels));
par.rh_labels = zeros(size(rh_labels));
for i = 1:length(ROIid)
    par.lh_labels(lh_labels == ROIid(i)) = 1;
    par.rh_labels(rh_labels == ROIid(i)) = 1;
end
lh_voxels = lh_FS_mesh.vertices(:, par.lh_labels==1);
rh_voxels = rh_FS_mesh.vertices(:, par.rh_labels==1);

rng(1,'twister');
% further split the ROI into small clusters
if(size(lh_voxels,2)>8)
    lh_kmeans = kmeans(lh_voxels',8);
    par.lh_labels(par.lh_labels==1) = lh_kmeans;
end
if(size(rh_voxels,2)>8)
    rh_kmeans = kmeans(rh_voxels',8);
    par.rh_labels(par.rh_labels==1) = rh_kmeans;
end

end


