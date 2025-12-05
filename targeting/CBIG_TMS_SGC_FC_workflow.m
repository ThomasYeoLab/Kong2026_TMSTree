function CBIG_TMS_SGC_FC_workflow(params)

if(~isfield(params,'subname'))
    error('Subject name params.subname is not specified!')
end
if(~isfield(params,'fmri_vol_file'))
    error('fMRI file params.fmri_vol_file is not specified!')
else
    if(iscell(params.fmri_vol_file))
        num_scans = length(params.fmri_vol_file);
    else
        params.fmri_vol_file = {params.fmri_vol_file};
        num_scans = 1;
    end
end

if(~isfield(params,'DLPFC_mask_file'))
    DLPFC_mask_file = 'NONE';
else
    DLPFC_mask_file = params.DLPFC_mask_file;
end
if(~isfield(params,'method'))
    params.method = 'group_weight';
    disp('Method is not specified. Using group_weight as default.')
end
if(~isfield(params,'unzip_flag'))
    params.unzip_flag = 1;
    disp('Unzip flag is not specified. Using 1 as default.')
end
if(strcmp(params.method, 'group_weight'))
    if(~isfield(params,'group_weight'))
        error('Group weight file params.group_weight is not specified!')
    else
        if(iscell(params.group_weight))
            num_group_weight = length(params.group_weight);
            if(num_group_weight ~= num_scans)
                error('Number of group weights is not equal to number of scans!')
            end
        else
            params.group_weight = {params.group_weight};
        end
    end
elseif(strcmp(params.method, 'SiddiqiFinalMap'))
    if(~isfield(params,'group_weight'))
        error('Group weight file params.group_weight is not specified!')
    else
        if(iscell(params.group_weight))
            num_group_weight = length(params.group_weight);
            if(num_group_weight ~= num_scans)
                error('Number of group weights is not equal to number of scans!')
            end
        else
            params.group_weight = {params.group_weight};
        end
    end
elseif(strcmp(params.method, 'MSHBM_network'))
    if(~isfield(params,'MSHBM_T1'))
        error('MSHBM T1 file params.MSHBM_T1 is not specified!')
    else
        if(iscell(params.MSHBM_T1))
            num_parcellations = length(params.MSHBM_T1);
            if(num_parcellations ~= num_scans)
                error('Number of parcellations is not equal to number of scans!')
            end
        else
            params.MSHBM_T1 = {params.MSHBM_T1};
        end
    end

    if(~isfield(params,'SGCFC_netids'))
        params.SGCFC_netids = [1,5,9,15];
        disp('netids is not specified. Using [1,9,5,15] as default.')
        disp('1: salience network B, 5: dorsal attention network A, 9: salience netwrok B, 15: dorsal attention network B')
    end
else
    error('Method is not specified correctly!')
end
if(~isfield(params,'SGCFC_prefix'))
    if(num_scans > 1)
        for i = 1:length(params.fmri_vol_file)
            params.SGCFC_prefix{i} = ['SGC_FC_' params.method '_' num2str(i)];
        end
    else
        params.SGCFC_prefix = {['SGC_FC_' params.method]};
    end
    disp('Prefix for SGC FC final output file is not specified. Using method name as default.')
else
    if(iscell(params.SGCFC_prefix))
        num_prefix = length(params.SGCFC_prefix);
        if(num_prefix ~= num_scans)
            error('Number of prefixes is not equal to number of scans!')
        end
    else
        params.SGCFC_prefix = {params.SGCFC_prefix};
    end
end
if(~isfield(params, 'TMS_out_dir'))
    error('Output directory params.TMS_out_dir is not specified!')
end

TMS_out_dir = fullfile(params.TMS_out_dir, params.subname, 'Ind_SGC_FC', params.method);
if(~exist(TMS_out_dir, 'dir'))
    mkdir(TMS_out_dir);
end

if(strcmp(params.method, 'group_weight'))
    ROI_file = params.group_weight;
elseif(strcmp(params.method, 'SiddiqiFinalMap'))
    ROI_file = params.group_weight;
elseif(strcmp(params.method, 'MSHBM_network'))
    for i = 1:num_scans
        MSHBM_file = params.MSHBM_T1{i};
        ROI_file{i} = fullfile(TMS_out_dir, [params.SGCFC_prefix{i} '_MSHBM_networks.nii.gz']);
        MSHBM = MRIread(MSHBM_file);
        MSHBM_new = zeros(size(MSHBM.vol));
        for netid = params.SGCFC_netids
            MSHBM_new(MSHBM.vol == (1000 + netid)) = 1;
        end
        MSHBM.vol = MSHBM_new;
        MRIwrite(MSHBM, ROI_file{i});
    end
end

% temporary directory for unzipping
if(params.unzip_flag == 1)
    tmp_dir = fullfile(params.TMS_out_dir, 'tmp_unzip');
    if(~exist(tmp_dir, 'dir'))
        mkdir(tmp_dir);
    end
    for i = 1:num_scans
        curr_fmri = params.fmri_vol_file{i};
        tmp_nii_file = fullfile(tmp_dir, [params.SGCFC_prefix{i} '_tmpfmriunzip.nii']);
        disp('Unzipping fMRI file ...')
        system(['zcat ' curr_fmri ' > ' tmp_nii_file]);
        disp('Unzip done.')
        params.fmri_vol_file{i} = tmp_nii_file;
    end
end
for i = 1:num_scans
    curr_fmri = params.fmri_vol_file{i};
    disp('Computing SGC FC ...')
    output_file = fullfile(TMS_out_dir, params.SGCFC_prefix{i});
    CBIG_TMS_load_part_nii_compute_FC(curr_fmri, ROI_file{i}, DLPFC_mask_file, output_file);
end
disp('SGC FC computation done.')
if(params.unzip_flag == 1)
    disp('Removing temporary files ...')
    delete(tmp_nii_file);
end
disp('Done.')



