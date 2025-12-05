classdef B1N_TMS_unit_test < matlab.unittest.TestCase
% Written by XUE Aihuiping and CBIG under CBIG TMS license

    methods (Test)
        function B1N_preproc_test(testCase)
            % This unit test will test the whole preprocessing
            addpath(fullfile(getenv('CBIG_CODE_DIR'), 'stable_projects', ...
                'preprocessing', 'CBIG_fMRI_Preproc2016', 'utilities'));
            script_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts';
            preproc_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/Preproc';
            raw_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/Raw';
            
            subject = 'B1N000'; % Fake subject ID
            t = 't1'; % Fake timepoint
            
            % Run preprocessing
            cmd = ['source ' script_dir '/unit_tests/B1N_TMS_unit_test_call_prep.sh'];
            system(cmd);
            
            cmdout = 1;
            while(cmdout ~= 0)
                cmd = 'ssh headnode "qstat | grep B1N_prep | grep `whoami` | wc -l"';
                [~, cmdout] = system(cmd);
%                 after job finishes, cmdout should be 0
                cmdout = str2num(cmdout(1: end-1));
                pause(60); % sleep for 1min and check again
            end
            
            % check volume files
            vol_stem = 'rest_skip4_mc_me_residc_interp_FDRMS0.2_DVARS50_bp_0.009_0.08.nii.gz';
            vol_file1 = fullfile(preproc_dir, 'PREPROC_REST', subject, [subject '_' t], 'bold', '001');
            vol_file1 = fullfile(vol_file1, [subject '_' t '_bld001_' vol_stem]);
            vol_file2 = fullfile(preproc_dir, 'PREPROC_REST', subject, [subject '_' t], 'bold', '001');
            vol_file2 = fullfile(vol_file2, [subject '_' t '_bld001_' vol_stem]);
            [corr_vol, vol_size] = CBIG_preproc_compare_two_vols(vol_file1, vol_file2);
            
            corr_vol_ex = corr_vol(~isnan(corr_vol));
            min_corr = min(corr_vol_ex);
            assert(min_corr > 0.999, ...
                    sprintf('volume min_corr of run001 is less than 0.999! The value is %f \n', ...
                    min_corr));

            % remove input and output directory
            status = rmdir(fullfile(raw_dir, 'DICOM', subject), 's');
            status = rmdir(fullfile(raw_dir, 'NIFTI_remove_pill', subject), 's');
            status = rmdir(fullfile(raw_dir, 'NIFTI', subject), 's');
            status = rmdir(fullfile(preproc_dir, 'logs', subject), 's');
            status = rmdir(fullfile(preproc_dir, 'REST_masks', subject), 's');
            delete(fullfile(preproc_dir, 'RECON_ALL', subject, 'fsaverage'));
            delete(fullfile(preproc_dir, 'RECON_ALL', subject, 'fsaverage5'));
            delete(fullfile(preproc_dir, 'RECON_ALL', subject, 'fsaverage6'));
            delete(fullfile(preproc_dir, 'RECON_ALL', subject, 'lh.EC_average'));
            delete(fullfile(preproc_dir, 'RECON_ALL', subject, 'rh.EC_average'));
            status = rmdir(fullfile(preproc_dir, 'RECON_ALL', subject, [subject '_' t]), 's');
            if (numel(dir(fullfile(preproc_dir, 'RECON_ALL', subject))) <= 2)
                status = rmdir(fullfile(preproc_dir, 'RECON_ALL', subject));
            end
            status = rmdir(fullfile(preproc_dir, 'PREPROC_REST', subject, [subject '_' t]), 's');
            if (numel(dir(fullfile(preproc_dir, 'PREPROC_REST', subject))) <= 2)
                status = rmdir(fullfile(preproc_dir, 'PREPROC_REST', subject));
            end
            status = rmdir(fullfile(preproc_dir, 'BETsurf', subject, [subject '_' t]), 's');
            if (numel(dir(fullfile(preproc_dir, 'BETsurf', subject))) <= 2)
                status = rmdir(fullfile(preproc_dir, 'BETsurf', subject));
            end
            
            % remove path
            rmpath(fullfile(getenv('CBIG_CODE_DIR'), 'stable_projects', ...
                'preprocessing', 'CBIG_fMRI_Preproc2016', 'utilities'));
        end
        
        function B1N_target_test(testCase)
            % This unit test will test the targeting
            script_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts';
            preproc_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/Preproc';
            results_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/TMS_results';
            
            subject = 'B1N000'; % Fake subject ID
            t = 't0'; % Fake timepoint
            
            % Run targeting
            cmd = ['source ' script_dir '/unit_tests/B1N_TMS_unit_test_call_target.sh'];
            system(cmd);
            
            cmdout = 1;
            while(cmdout ~= 0)
                cmd = 'ssh headnode "qstat | grep B1N_tar | grep `whoami` | wc -l"';
                [~, cmdout] = system(cmd);
                % after job finishes, cmdout should be 0
                cmdout = str2num(cmdout(1: end-1));
                pause(60); % sleep for 1min and check again
            end
            
            ref_result = load(fullfile(results_dir, 'target_results', 'group_weight', ...
                'B1N001_t0', 'MSHBM_scalp_target_results', 'MSHBM_target_results.mat'));
            test_result = load(fullfile(results_dir, 'target_results', 'group_weight', ...
                [subject '_' t], 'MSHBM_scalp_target_results', 'MSHBM_target_results.mat'));
            
            assert(isequal(ref_result.Opt.cenRAS, test_result.Opt.cenRAS), ...
                sprintf('Output results are not the same!'));
            
            % remove input and output directory
            status = rmdir(fullfile(preproc_dir, 'PREPROC_REST', subject, [subject '_' t]), 's');
            if (numel(dir(fullfile(preproc_dir, 'PREPROC_REST', subject))) <= 2)
                status = rmdir(fullfile(preproc_dir, 'PREPROC_REST', subject));
            end
            delete(fullfile(preproc_dir, 'RECON_ALL', subject, [subject '_' t]));
            if (numel(dir(fullfile(preproc_dir, 'RECON_ALL', subject))) <= 2)
                status = rmdir(fullfile(preproc_dir, 'RECON_ALL', subject));
            end
            delete(fullfile(preproc_dir, 'BETsurf', subject, [subject '_' t]));
            if (numel(dir(fullfile(preproc_dir, 'BETsurf', subject))) <= 2)
                status = rmdir(fullfile(preproc_dir, 'BETsurf', subject));
            end
            status = rmdir(fullfile(results_dir, 'logs', subject), 's');
            status = rmdir(fullfile(results_dir, 'gMSHBM_parcellation', subject), 's');
            status = rmdir(fullfile(results_dir, 'Ind_SGC_FC', 'group_weight', [subject '_' t]), 's');
            status = rmdir(fullfile(results_dir, 'M1_results', 'group_weight', [subject '_' t]), 's');
            status = rmdir(fullfile(results_dir, 'MSHBM_400ROI_ind_vol', [subject '_' t]), 's');
            status = rmdir(fullfile(results_dir, 'MSHBM_networks_ind_vol', [subject '_' t]), 's');
            status = rmdir(fullfile(results_dir, 'MSHBM_parcellation', subject), 's');
            status = rmdir(fullfile(results_dir, 'params', [subject '_' t]), 's');
            status = rmdir(fullfile(results_dir, 'T1_data', 'groupFC', subject), 's');
            status = rmdir(fullfile(results_dir, 'T1_data', 'ROIs', subject), 's');
            status = rmdir(fullfile(results_dir, 'target_results', 'group_weight', [subject '_' t]), 's');
        end
        
        function B1N_remove_pill_test(testCase)
            % This unit test will test removing the E-pill
            script_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts';
            preproc_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/Preproc';
            ref_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/Raw/NIFTI_remove_pill/B1N001/B1N001_t0';
            output_dir = '/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/Raw/NIFTI_remove_pill/unit_test';
            if(exist(output_dir, 'dir'))
                rmdir(output_dir, 's')
            end
            mkdir(output_dir);
            
            addpath(fullfile(script_dir, 'remove_pill'));
            
            % Run targeting
            cmd = ['source ' script_dir '/unit_tests/B1N_TMS_unit_test_remove_pill.sh -r ' ...
                preproc_dir '/RECON_ALL/B1N001/B1N001_t0 -o ' output_dir];
            system(cmd);
            
            B1N_remove_pill(fullfile(output_dir, 'temp'), [169 43 158], 80, 7);
            
            ref = MRIread(fullfile(ref_dir, 'B1N001_t0_rm_pill.nii'));
            output = MRIread(fullfile(output_dir, 'temp', 'final_rm_pill.nii'));
            
            max_diff = max(abs(ref.vol(:) - output.vol(:)));
            assert(max_diff < 1e-6, 'maximum difference greater than 1e-6');
            
            
            % remove input and output directory
            status = rmdir(output_dir, 's');
            
            rmpath(fullfile(script_dir, 'remove_pill'));
        end
    end
end