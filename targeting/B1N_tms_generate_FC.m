function B1N_tms_generate_FC(PREPROC_REST_DIR, ROI_out_dir, FC_out_dir, TMS_out_dir, nrun, FD, DVARS, reduce_mem_flag)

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
    
% extract subject name, which is the last folder in the path
[~, subname] = fileparts(PREPROC_REST_DIR);

if (reduce_mem_flag == 0)

    fmri_vol_file = fullfile(PREPROC_REST_DIR, 'bold', nrun,...
                [subname '_bld' nrun '_rest_*' FD '_DVARS' DVARS '_bp_0.009_0.08_T1_sm4_loosemask.nii.gz']);
    % find fmri_vol_file and assign it
    fmri_vol_file = dir(fmri_vol_file);
    fmri_vol_file = fullfile(PREPROC_REST_DIR, 'bold', nrun, fmri_vol_file.name);

    DLPFC_mask_file = fullfile(ROI_out_dir,['DLPFC_ROI_' subname '_T1.nii.gz']);

    tmp_dir = fullfile(TMS_out_dir, 'unziptmp');
    mkdir(tmp_dir);
    tmp_nii_file = fullfile(tmp_dir, [subname '_' nrun '_tmp.nii']);
    disp(['Processing ' subname ' ' nrun]);
    disp(['fmri file: ' fmri_vol_file]);
    disp(['TMS_out_dir: ' TMS_out_dir]);
    disp(['tmp_nii_file: ' tmp_nii_file]);
    if(~exist(tmp_nii_file, 'file'))
        disp('Unzipping the fmri file...');
        system(['zcat ' fmri_vol_file ' > ' tmp_nii_file]);
    end
    if(~exist(tmp_nii_file, 'file'))
        error('Cannot find the temporary file');
    end

    params.subname = subname;
    params.fmri_vol_file = tmp_nii_file;
    params.TMS_out_dir = TMS_out_dir;
    params.DLPFC_mask_file = DLPFC_mask_file;
    params.method = 'group_weight';
    params.group_weight = fullfile(FC_out_dir, ['SGC_FC_' subname '_T1_exclude_DLPFC_GMonly.nii.gz']);
    params.SGCFC_prefix = ['SGC_FC_group_weight_' nrun];

    params.unzip_flag = 0;
    CBIG_TMS_SGC_FC_workflow(params);

    output_file = fullfile(TMS_out_dir, subname, 'Ind_SGC_FC', 'group_weight', [params.SGCFC_prefix '_DLPFC.nii.gz']);
    if(exist(output_file, 'file'))
        if exist(tmp_nii_file, 'file')
            delete(tmp_nii_file);
        end
    else
        error('Cannot find the output file: %s', output_file);
    end
else
    disp('!!! Reduce Memory Enabled !!!');
    fmri_vol_file = fullfile(PREPROC_REST_DIR, 'bold', nrun,...
                [subname '_bld' nrun '_rest_*' FD '_DVARS' DVARS '_bp_0.009_0.08_sm4_loosemask.nii.gz']);
    % find fmri_vol_file and assign it
    fmri_vol_file = dir(fmri_vol_file);
    fmri_vol_file = fullfile(PREPROC_REST_DIR, 'bold', nrun, fmri_vol_file.name);

    DLPFC_mask_file = fullfile(ROI_out_dir,['DLPFC_ROI_' subname '_T1.nii.gz']);
    reg_file = fullfile(PREPROC_REST_DIR, 'bold', nrun, [subname '_bld' nrun '_*_reg.dat']);
    reg_file = dir(reg_file);
    reg_file = fullfile(PREPROC_REST_DIR, 'bold', nrun, reg_file.name);
    norm_file = fullfile(PREPROC_REST_DIR, 'vol', 'norm.nii.gz');
    % MASK_DIR is PREPROC_REST_DIR but replace 'PREPROC_REST' with 'REST_masks'
    MASK_DIR = strrep(PREPROC_REST_DIR, 'PREPROC_REST', 'REST_masks');
    loosebrainmask_file = fullfile(MASK_DIR, 'loosebrainmask.bin.nii.gz');


    disp(['Processing ' subname ' ' nrun]);
    disp(['T2 fmri file: ' fmri_vol_file]);
    disp(['TMS_out_dir: ' TMS_out_dir]);
    disp(['DLPFC_mask_file: ' DLPFC_mask_file]);
    disp(['reg_file: ' reg_file]);
    disp(['T1 norm_file: ' norm_file]);

    params.subname = subname;
    params.fmri_vol_file = fmri_vol_file;
    params.TMS_out_dir = TMS_out_dir;
    params.DLPFC_mask_file = DLPFC_mask_file;
    params.method = 'group_weight';
    params.group_weight = fullfile(FC_out_dir, ['SGC_FC_' subname '_' nrun '_T2_exclude_DLPFC_GMonly.nii.gz']);
    params.SGCFC_prefix = ['SGC_FC_group_weight_' nrun];
    params.reg_file = reg_file;
    params.norm_file = norm_file;
    params.loosebrainmask = loosebrainmask_file;

    CBIG_TMS_SGC_FC_workflow_LITE(params);
    output_file = fullfile(TMS_out_dir, subname, 'Ind_SGC_FC', 'group_weight', [params.SGCFC_prefix '_T2toT1.nii.gz']);
    if(exist(output_file, 'file'))
        disp('Done.');
    else
        error('Cannot find the output file: %s', output_file);
    end

end
end    