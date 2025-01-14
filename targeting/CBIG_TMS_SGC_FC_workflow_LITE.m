function CBIG_TMS_SGC_FC_workflow_LITE(params)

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
if(~isfield(params,'reg_file'))
    error('T1-T2 Registration file params.reg_file is not specified!')
else
    if(iscell(params.reg_file))
        num_reg_file = length(params.reg_file);
        if(num_reg_file ~= num_scans)
            error('Number of T1-T2 registration files is not equal to number of scans!')
        end
    else
        params.reg_file = {params.reg_file};
    end
end
if(~isfield(params,'norm_file'))
    error('T1 normalization file params.norm_file is not specified!')
else
    norm_file = params.norm_file;
end
if(~isfield(params,'DLPFC_mask_file'))
    DLPFC_mask_file = 'NONE';
else
    DLPFC_mask_file = params.DLPFC_mask_file;
end
if(~isfield(params,'loosebrainmask'))
    error('loosebrainmask is not specified!')
else
    loosebrainmask = params.loosebrainmask;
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

disp('Computing SGC FC using LITE version with less memory...')

TMS_out_dir = fullfile(params.TMS_out_dir, params.subname, 'Ind_SGC_FC', params.method);
if(~exist(TMS_out_dir, 'dir'))
    mkdir(TMS_out_dir);
end

if(strcmp(params.method, 'group_weight'))
    ROI_file = params.group_weight;
elseif(strcmp(params.method, 'SiddiqiFinalMap'))
    ROI_file = params.group_weight;
end

for i = 1:num_scans
    curr_fmri = params.fmri_vol_file{i};
    disp('Computing SGC FC in T2 ...')
    output_file = fullfile(TMS_out_dir, params.SGCFC_prefix{i});
    curr_data = MRIread(curr_fmri);
    SGC_ROI = MRIread(ROI_file{i});
    curr_SGC_ts = zeros(1,size(curr_data.vol,4));
    curr_SGC_ts(:,:) = nansum(nansum(nansum(curr_data.vol.*SGC_ROI.vol,1),2),3); 
    curr_SGC_map = CBIG_TMS_compute_4D_corr(curr_data.vol, curr_SGC_ts);
    SGC_ROI.vol = curr_SGC_map;
    MRIwrite(SGC_ROI, [output_file '_T2.nii.gz']);

    % project SGC FC to T1
    disp('Projecting SGC FC to T1 ...')
    reg_file = params.reg_file{i};
    T2_to_T1_cmd = ['mri_vol2vol --mov ' output_file '_T2.nii.gz --targ ' norm_file ' --reg ' reg_file ' --o ' output_file '_T2toT1.nii.gz'];
    system(T2_to_T1_cmd);

    % check if projection is successful
    if(~exist([output_file '_T2toT1.nii.gz'], 'file'))
        error('Projection from T2 to T1 failed!')
    end

    % apply loose brain mask
    disp('Applying loose brain mask ...')
    loosebrainmask = MRIread(loosebrainmask);
    SGC_ROI = MRIread([output_file '_T2toT1.nii.gz']);
    SGC_ROI.vol = SGC_ROI.vol.*loosebrainmask.vol;
    MRIwrite(SGC_ROI, [output_file '_T2toT1.nii.gz']);

    % apply DLPFC mask
    if(~strcmp(DLPFC_mask_file, 'NONE'))
        disp('DLPFC mask is not NONE, applying DLPFC mask ...');
        DLPFC_mask = MRIread(DLPFC_mask_file);
        SGC_ROI = MRIread([output_file '_T2toT1.nii.gz']);
        SGC_ROI.vol = SGC_ROI.vol.*DLPFC_mask.vol;
        MRIwrite(SGC_ROI, [output_file '_T2toT1_DLPFC.nii.gz']);
    end
end
disp('SGC FC computation done.')
disp('Done.')



