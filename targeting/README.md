# B1N targeting scripts

**IMPORTANT NOTICE FOR RELEASING:**

```
Please do not release the raw code `CBIG_TMS_MSHBM_target_scalp` and `CBIG_TMS_M1_target_scalp` under `targeting`. Instead, you should compile the wrapper script calling these functions `B1N_tms_FC_target` and only release the complied version. Please note that it's possible you don't use the `B1N_tms_FC_target.m` script but have your own version which calls the `CBIG_TMS_MSHBM_target_scalp` code. In that case please also make sure you compile your own version before releasing the code. This is to protect the internal code. Thank you for your understanding! If you are not sure how to do this, please contact the Ruby Kong (roo.cone@gmail.com) for help. 
```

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

### Compiling the wrapper script
To compile the wrapper script `B1N_tms_FC_target.m`, you can use the following command in MATLAB:

```
mcc -m B1N_tms_FC_target.m
```

