# B1N targeting scripts

This directory contains scripts for targeting the B1N participants. The directory contains scripts with two sets of prefixes: `B1N_tms_` and `CBIG_TMS_`. The `B1N_tms_` scripts are specific to the B1N dataset, while the `CBIG_TMS_` scripts are general and can be used for any dataset. `B1N_tms_` scripts are wrappers for the `CBIG_TMS_` scripts. `B1N_tms_target_wrapper.m` is the main wrapper script for the targeting pipeline. It takes the subject ID and a timepoint as arguments and runs the targeting pipeline for that subject on that timepoint. 

## CBIG TMS targeting pipeline

### Projecting ROIs and group-average SGC FC map from MNI space to native T1 space
+ CBIG_TMS_project_ROIs_and_group_SGC_FC_to_T1.sh
    + This script projects the ROIs and group-average SGC FC map from MNI space to native T1 space. This is a general script.

### Estimating individual-specific parcellations
+ CBIG_TMS_gMSHBM_parcellation_workflow.m [optional]
    + This script estimates the 400-ROI gMSHBM parcellations, which are then used for estimating targeting ROIs for M1. This is a general script.
+ CBIG_TMS_MSHBM_parcellation_workflow.m
    + This script estimates the 17-network MSHBM parcellations, which are then used for estimating targeting ROIs for FC-guided DLPFC. This is a general script.

### Generating individual SGC FC maps
+ CBIG_TMS_SGC_FC_workflow.m
    + This script generates individual SGC FC maps. This script takes the group-average SGC FC map in individual T1 space and uses it as a weight map to obtain the individual SGC timeseries. The individual SGC timeseries are then used to calculate the individual SGC FC maps. This is a general script.

### Identifying targeting locations
+ CBIG_TMS_M1_target_scalp.m [optional]
    + This script identifies the targeting locations for M1 based on target ROIs selected by 400-ROI gMSHBM parcellation. This is a general script. This script will use voxel distance to scalp as restrictions to restrict the targeting locations to be on the gyri.
+ CBIG_TMS_MSHBM_target_scalp.m
    + This script identifies the targeting locations for FC-guided DLPFC based on target ROIs selected by 17-network MSHBM parcellation. This is a general script. This script will use voxel distance to scalp as restrictions to restrict the targeting locations to be on the gyri.

### Locating BeamF3 target [optional]
+ CBIG_TMS_identify_target_with_entry.m
    + This script locates the BeamF3 target based on entry RAS coordinates. This assumes the entry RAS coordinates have been manually identified on the T1 image. This is a general script.

### Reporting targeting locations
+ CBIG_TMS_report_results.m
    + This script reports the targeting locations for M1 and FC-guided DLPFC. This is a general script.

## B1N TMS targeting pipeline

The main wrapper will call the following scripts in order:

+ CBIG_TMS_project_ROIs_and_group_SGC_FC_to_T1.sh
+ B1N_tms_parcellation.m
+ B1N_tms_generate_FC.m
+ B1N_tms_FC_target.m


```
# MNI ROIs (This is precomputed)
DLPFC_MNI2mm=${B1N_LIB_DIR}/lib_data/group_data/MNI_ROIs/DLPFCsphere_bin.nii.gz
SGC_MNI2mm=${B1N_LIB_DIR}/lib_data/group_data/MNI_ROIs/SGCsphere_bin.nii.gz

# HCP SGC FC map
SGC_FC_map=${B1N_LIB_DIR}/lib_data/group_data/SGC_FC_group/HCP_SGC_seed_map_group_average_mean.nii.gz

CBIG_TMS_project_ROIs_and_group_SGC_FC_to_T1.sh \
    -recon-all ${RECON_ALL_DIR} \
    -preproc-rest ${PREPROC_REST_DIR} -mask ${MASK_DIR} \
    -roi-out ${ROI_out_dir} -fc-out ${FC_out_dir} \
    -DLPFC-MNI2mm ${DLPFC_MNI2mm} -SGC-MNI2mm ${SGC_MNI2mm} -SGC-FC-map ${SGC_FC_map}"
```

```
B1N_tms_parcellation(${PREPROC_REST_DIR}, ${RECON_ALL_DIR}, ${MSHBM_out_dir}, ${gMSHBM_out_dir}, ${TMS_out_dir}, ${FD}, ${DVARS})
```

```
% Note that the last argument '1' indicates to use the reduce memory option
B1N_tms_generate_FC(${PREPROC_REST_DIR}, ${ROI_out_dir}, ${FC_out_dir}, ${TMS_out_dir}, ${nrun}, ${FD}, ${DVARS},'1')
```

```
% Note that the last argument '1' indicates to use the reduce memory option
B1N_tms_FC_target(${PREPROC_REST_DIR}, ${MASK_DIR}, ${BETsurf_DIR}, ${ROI_out_dir}, ${TMS_out_dir}, '1')
```

Target results will be saved in `${TMS_out_dir}/target_results/group_weight/MSHBM_scalp_target_results_LITE/MSHBM_target_results.mat`. If you load this mat file, the final target should be the `Opt.cenRAS(1,:)`. The rest coordinates `Opt.cenRAS(2:end,:)` are other candidate targets. 


