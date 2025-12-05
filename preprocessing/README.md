# B1N preprocessing scripts

This directory contains scripts for preprocessing the B1N data. The preprocessing steps are as follows:

## Recon-all

+ B1N_preproc_reconall.sh
    + This script runs the recon-all pipeline on the T1 data. This is a general script.
+ B1N_preproc_reconall_wrapper.sh
    + This script is a wrapper for the recon-all pipeline. It takes the subject ID and a timepoint as arguments and runs the recon-all pipeline on the T1 data for that subject on that timepoint.

## CBIG preprocessing

+ B1N_preproc_rest.sh
    + This script runs the CBIG preprocessing pipeline on the resting state data. This is a general script.
+ B1N_preproc_rest_wrapper.sh
    + This script is a wrapper for the CBIG preprocessing pipeline. It takes the subject ID and a timepoint as arguments and runs the CBIG preprocessing pipeline on the resting state data for that subject on that timepoint.
+ CBIG preprocessing config file
    ```
    CBIG_preproc_deoblique
    CBIG_preproc_skip -skip 4
    CBIG_preproc_fslmcflirt_outliers -FD_th 0.2 -DV_th 50 -discard-run 50 -rm-seg 5 -spline_final
    CBIG_preproc_multiecho_denoise -echo_number 3 -echo_time 12,29.75,47.5 -nocleanup
    CBIG_preproc_bbregister
    CBIG_preproc_regress -whole_brain -wm -csf -motion12_itamar -detrend_method detrend -per_run -censor -polynomial_fit 1
    CBIG_preproc_censor 
    CBIG_preproc_bandpass -low_f 0.009 -high_f 0.08 -detrend 
    CBIG_preproc_QC_greyplot -FD_th 0.2 -DV_th 50
    CBIG_preproc_native2fsaverage -proj fsaverage6 -sm 6 -down fsaverage5
    #CBIG_preproc_FC_metrics -Pearson_r -censor 
    CBIG_preproc_native2mni_ants -final_mask ${FSL_DIR}/data/standard/MNI152_T1_2mm_brain_mask_dil.nii.gz -sm 4
    ```
## Projecting preprocessed data from native functional space to native T1 space

+ B1N_preproc_func2T1.sh
    + This script projects the preprocessed resting state data from native functional space to native T1 space. This is a general script.
+ B1N_preproc_func2T1_wrapper.sh
    + This script is a wrapper for the projection of preprocessed resting state data from native functional space to native T1 space. It takes the subject ID and a timepoint as arguments and runs the projection for that subject on that timepoint.

## BET skull mesh extraction

+ B1N_preproc_BETsurf.sh
    + This script extracts the skull mesh from the T1 data using the BET toolbox. This is a general script.
+ B1N_preproc_BETsurf_wrapper.sh
    + This script is a wrapper for the extraction of the skull mesh from the T1 data using the BET toolbox. It takes the subject ID and a timepoint as arguments and runs the extraction for that subject on that timepoint.

## All in 1 single wrapper

By default, we run the following script to go through all the preprocessing steps for a given subject and timepoint:

+ B1N_preproc_allin1.sh
    + This script runs all the preprocessing steps for a given subject and timepoint. It takes the subject ID and a timepoint as arguments and runs all the preprocessing steps for that subject on that timepoint.
+ submit_B1N_preproc_allin1.sh
    + This script is a wrapper to submit the B1N_preproc_allin1.sh script to the cluster. It takes the subject ID and a timepoint as arguments and submits the B1N_preproc_allin1.sh script to the cluster for that subject on that timepoint.

The entire process will take 20 hours to run on the cluster with 110GB of memory with 4 cpus. 