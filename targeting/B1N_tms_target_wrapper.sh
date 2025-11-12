#/bin/bash
# This is a wrapper script to find target for a B1N subject at a timepoint
#
# This script takes inputs:
# -s: subname, the subject name
# -t: the timepoint, default is t0
# -f: FD, the FD threshold, default is 0.2
# -d: DVARS, the DVARS threshold, default is 50
# -g: groupname, the group name, default is B1N
# -skip-MNI2T1: skip the step of projecting MNI ROIs to T1 space
# -skip-MSHBM: skip the step of generating personalized parcellations
# -skip-FC: skip the step of generating individual SGC FC map
# -skip-target: skip the step of identifying TMS targets
# -skip-report: skip the step of generating TMS target report
# -reduce-mem: reduce memory usage by performing the analysis in T2 space

# Default values for parameters
subname=""
t="t0"
FD="0.2"
DVARS="50"
groupname="B1N"
skip_MNI2T1=false
skip_MSHBM=false
skip_FC=false
skip_target=false
skip_report=false
reduce_mem=false
# Default patient information
patient_info_name="NA"
patient_info_nric="NA"
patient_info_gender="NA"
patient_info_dob="2025-01-01"  # Default date of birth
institution_name="NA"
account_number="NA"
license_number="SG-R-XXXX"

# Function to display usage
usage() {
    echo "Usage: $0 -s <subname> [-t <timepoint>] [-f <FD>] [-d <DVARS>] [-g <groupname>] \
    [-patient-info-name <patient_name>] [-patient-info-nric <NRIC>] [-patient-info-gender <gender>] \
    [-patient-info-dob <dob>] [-institution_name <institution_name>] [-account_number <account_number>] \
    [--skip-MNI2T1] [--skip-MSHBM] [--skip-FC] [--skip-target] [--skip-report] [--reduce-mem]"
    echo "  -s: subname (required)"
    echo "  -t: timepoint (default: t0)"
    echo "  -f: FD threshold (default: 0.2), this should be consistent with preprocessing config file FD"
    echo "  -d: DVARS threshold (default: 50), this should be consistent with preprocessing config file DVARS"
    echo "  -g: group name (default: B1N)"
    echo "  -patient-info-name: patient name (default: NA)"
    echo "  -patient-info-nric: patient NRIC (default: NA)"
    echo "  -patient-info-gender: patient gender (default: NA)"
    echo "  -patient-info-dob: patient date of birth (default: 2025-01-01)"
    echo "  -institution_name: institution name (default: NA)"
    echo "  -account_number: account number (default: NA)"
    echo "  -license_number: license number (default: SG-R-XXXX)"
    echo "  --skip-MNI2T1: skip the step of projecting MNI ROIs to T1 space"
    echo "  --skip-MSHBM: skip the step of generating personalized parcellations"
    echo "  --skip-FC: skip the step of generating individual SGC FC map"
    echo "  --skip-target: skip the step of identifying TMS targets"
    echo "  --skip-report: skip the step of generating TMS target report"
    echo "  --reduce-mem: reduce memory usage by performing the analysis in T2 space"
    exit 1
}

# Parse input arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -s)
            subname="$2"
            shift 2
            ;;
        -t)
            t="$2"
            shift 2
            ;;
        -f)
            FD="$2"
            shift 2
            ;;
        -d)
            DVARS="$2"
            shift 2
            ;;
        -g)
            groupname="$2"
            shift 2
            ;;
        -patient-info-name)
            patient_info_name="$2"
            shift 2
            ;;
        -patient-info-nric)
            patient_info_nric="$2"
            shift 2
            ;;
        -patient_info_gender)
            patient_info_gender="$2"
            shift 2
            ;;
        -patient_info_dob)
            patient_info_dob="$2"
            shift 2
            ;;
        -institution_name)
            institution_name="$2"
            shift 2
            ;;
        -account_number)
            account_number="$2"
            shift 2
            ;;
        -license_number)
            license_number="$2"
            shift 2
            ;;
        --skip-MNI2T1)
            skip_MNI2T1=true
            shift
            ;;
        --skip-MSHBM)
            skip_MSHBM=true
            shift
            ;;
        --skip-FC)
            skip_FC=true
            shift
            ;;
        --skip-target)
            skip_target=true
            shift
            ;;
        --skip-report)
            skip_report=true
            shift
            ;;
        --reduce-mem)
            reduce_mem=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Check if mandatory arguments are provided
if [[ -z "$subname" ]]; then
    echo "Error: -s <subname> is required."
    usage
fi

# Check if reduce_mem is set
if [ "$reduce_mem" == true ]; then
    echo "!!! Reduce Memory Enabled !!!"
    reduce_mem_flag="1"
else
    reduce_mem_flag="0"
fi

source $B1N_CODE_DIR/config/config.sh


### Prepare the paths
# RECON_ALL_DIR: the directory where the recon-all output is stored
RECON_ALL_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/RECON_ALL/${subname}/${subname}_${t}
# PREPROC_REST_DIR: the directory where the preprocessed resting state data is stored
PREPROC_REST_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/PREPROC_REST/${subname}/${subname}_${t}
# MASK_DIR: the directory where the gray matter masks and loose masks are stored 
MASK_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/REST_masks/${subname}/${subname}_${t}
# BETsurf_DIR: the directory where the skull mesh output is stored
BETsurf_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/BETsurf/${subname}/${subname}_${t}

### Prepare the output directories
TMS_out_dir=${B1N_OUT_DIR}/${groupname}/TMS_results
ROI_out_dir=${TMS_out_dir}/${subname}_${t}/T1_data/ROIs
FC_out_dir=${TMS_out_dir}/${subname}_${t}/T1_data/groupFC
MSHBM_out_dir=${TMS_out_dir}/${subname}_${t}/MSHBM_parcellation
gMSHBM_out_dir=${TMS_out_dir}/${subname}_${t}/gMSHBM_parcellation

#print out the paths
echo "RECON_ALL_DIR: $RECON_ALL_DIR"
echo "PREPROC_REST_DIR: $PREPROC_REST_DIR"
echo "MASK_DIR: $MASK_DIR"
echo "BETsurf_DIR: $BETsurf_DIR"
echo "TMS_out_dir: $TMS_out_dir"
echo "ROI_out_dir: $ROI_out_dir"
echo "FC_out_dir: $FC_out_dir"
echo "MSHBM_out_dir: $MSHBM_out_dir"
echo "gMSHBM_out_dir: $gMSHBM_out_dir"


# CBIG_CODE_DIR: the directory where the CBIG repo is stored, it's a global variable defined in config.sh
if [[ "$CBIG_CODE_DIR" == *"CBIG-0.33.0-An2024_DeepResBat"* ]]; then
    echo "Current CBIG repo is using the correct version: CBIG-0.33.0-An2024_DeepResBat"
else
    echo "CBIG repo is not using the correct version: CBIG-0.33.0-An2024_DeepResBat"
    exit 1
fi


FD_file=${PREPROC_REST_DIR}/FD_threshold.txt
DVARS_file=${PREPROC_REST_DIR}/DVARS_threshold.txt
if [ -f $FD_file ]; then
    FD=$(cat $FD_file)
    echo "FD threshold set to $FD from file."
else
    echo "FD threshold file not found. Using default FD: $FD"
fi
if [ -f $DVARS_file ]; then
    DVARS=$(cat $DVARS_file)
    echo "DVARS threshold set to $DVARS from file."
else
    echo "DVARS threshold file not found. Using default DVARS: $DVARS"
fi


### Step1. Project MNI ROIs and group SGC FC to T1 space
echo "#######################################"
echo "#### Step1. MNI => T1 space"
echo "#######################################"

MNI2t1_lastoutfile=${FC_out_dir}/SGC_FC_${subname}_${t}_T1_exclude_DLPFC_GMonly.nii.gz
if [ "$skip_MNI2T1" == true ]; then
    if [ -s $MNI2t1_lastoutfile ]; then
        echo "MNI ROIs and group SGC FC have been projected to T1 space. Skip this step."
    else
        echo "ERROR: MNI files have not been projected to T1 space. Please run this step."
        echo "SGC FC map missing: $MNI2t1_lastoutfile"
        exit 1
    fi
else
    echo "Projecting MNI ROIs to T1 space ..."
    # MNI ROIs (This is precomputed)
    DLPFC_MNI2mm=${B1N_LIB_DIR}/lib_data/group_data/MNI_ROIs/DLPFCsphere_bin.nii.gz
    SGC_MNI2mm=${B1N_LIB_DIR}/lib_data/group_data/MNI_ROIs/SGCsphere_bin.nii.gz

    # HCP SGC FC map
    SGC_FC_map=${B1N_LIB_DIR}/lib_data/group_data/SGC_FC_group/HCP_SGC_seed_map_group_average_mean.nii.gz

    # If MNI files are not found, exit
    if [ ! -s $DLPFC_MNI2mm ] || [ ! -s $SGC_MNI2mm ] || [ ! -s $SGC_FC_map ]; then
        echo "ERROR: MNI ROIs or SGC FC map not found"
        echo "DLPFC_MNI2mm: $DLPFC_MNI2mm"
        echo "SGC_MNI2mm: $SGC_MNI2mm"
        echo "SGC_FC_map: $SGC_FC_map"
        echo "Please check the B1N_LIB_DIR: $B1N_LIB_DIR"
        exit 1
    fi

    # Project MNI DLPFC SGC ROIs and group-average HCP SGC FC map to T1 space 
    step1_cmd=${B1N_CODE_DIR}/targeting/CBIG_TMS_project_ROIs_and_group_SGC_FC_to_T1.sh
    step1_cmd="$step1_cmd -recon-all ${RECON_ALL_DIR} \
    -preproc-rest ${PREPROC_REST_DIR} -mask ${MASK_DIR} \
    -roi-out ${ROI_out_dir} -fc-out ${FC_out_dir} \
    -DLPFC-MNI2mm ${DLPFC_MNI2mm} -SGC-MNI2mm ${SGC_MNI2mm} -SGC-FC-map ${SGC_FC_map}"
    echo $step1_cmd
    eval $step1_cmd
fi

### Step2. Generate personalized parcellations
echo "#######################################"
echo "#### Step2. Personalized parcellations"
echo "#######################################"

step2_lastoutfile=${TMS_out_dir}/${subname}_${t}/MSHBM_400ROI_ind_vol/target_ROI.nii.gz
if [ "$skip_MSHBM" == true ]; then
    if [ -s $step2_lastoutfile ]; then
        echo "Personalized parcellations have been generated. Skip this step."
    else
        echo "ERROR: Personalized parcellations have not been generated. Please run this step."
        echo "Personalized parcellations missing: $step2_lastoutfile"
        exit 1
    fi
else
    echo "Generating personalized parcellations ..."
    # B1N_tms_parcellation: the compiled code for generating personalized parcellations
    step2_cmd=${B1N_CODE_DIR}/targeting/B1N_tms_parcellation
    step2_cmd="$step2_cmd ${PREPROC_REST_DIR} ${RECON_ALL_DIR} ${MSHBM_out_dir} ${gMSHBM_out_dir} ${TMS_out_dir} ${FD} ${DVARS}"
    echo $step2_cmd
    eval $step2_cmd
    if [ ! -s $step2_lastoutfile ]; then
        echo "ERROR: Step2 failed! No personalized parcellations found"
        exit 1
    fi
fi

### Step3. Generate individual SGC FC map for each bold run
echo "#######################################"
echo "#### Step3. Individual SGC FC map"
echo "#######################################"

# check how many runs are there
BOLD_remain=$PREPROC_REST_DIR/logs/${subname}_${t}.bold
# BOLD_remain only has 1 row and multiple columns
# check if BOLD_remain is empty
if [ ! -s $BOLD_remain ]; then
    echo "No BOLD files found after preprocessing"
    exit 1
fi
# assign the first row of BOLD_remain to BOLD_runs
BOLD_runs=$(awk 'NR==1' $BOLD_remain)
for nrun in $BOLD_runs; do
    if [ "$reduce_mem" == true ]; then
        step3_lastoutfile=${TMS_out_dir}/${subname}_${t}/Ind_SGC_FC/group_weight/SGC_FC_group_weight_${nrun}_T2toT1_DLPFC.nii.gz
    else
        step3_lastoutfile=${TMS_out_dir}/${subname}_${t}/Ind_SGC_FC/group_weight/SGC_FC_group_weight_${nrun}_DLPFC.nii.gz
    fi
    if [ "$skip_FC" == true ]; then
        if [ -s $step3_lastoutfile ]; then
            echo "Individual SGC FC map for run ${nrun} has been generated. Skip this step."
        else
            echo "ERROR: Individual SGC FC map for run ${nrun} has not been generated. Please run this step."
            echo "Individual SGC FC map missing: $step3_lastoutfile"
            exit 1
        fi
    else    
        # generate individual SGC FC map for each bold run
        # B1N_tms_generate_FC: the compiled code for generating individual SGC FC map
        echo "Generating individual SGC FC map for run ${nrun} ..."
        step3_cmd=${B1N_CODE_DIR}/targeting/B1N_tms_generate_FC
        step3_cmd="$step3_cmd ${PREPROC_REST_DIR} ${ROI_out_dir} ${FC_out_dir} ${TMS_out_dir} ${nrun} ${FD} ${DVARS} ${reduce_mem_flag}"
        echo $step3_cmd
        eval $step3_cmd
        step3_cmd=""
        if [ ! -s $step3_lastoutfile ]; then
            echo "ERROR: Step3 failed! No individual SGC FC map found for run ${nrun}"
            exit 1
        fi
    fi
done

### Step4. Identify M1 and FC-guided DLPFC TMS target
echo "#######################################"
echo "#### Step4. Identify TMS targets"
echo "#######################################"
if [ "$reduce_mem" == true ]; then
    step4_lastoutfile=${TMS_out_dir}/${subname}_${t}/target_results/group_weight/MSHBM_scalp_target_results_LITE/MSHBM_target_results.mat
else
    step4_lastoutfile=${TMS_out_dir}/${subname}_${t}/target_results/group_weight/MSHBM_scalp_target_results/MSHBM_target_results.mat
fi
if [ "$skip_target" == true ]; then
    if [ -s $step4_lastoutfile ]; then
        echo "TMS targets have been identified. Skip this step."
    else
        echo "ERROR: TMS targets have not been identified. Please run this step."
        echo "TMS targets missing: $step4_lastoutfile"
        exit 1
    fi
else
    # B1N_tms_FC_target: the compiled code for identifying TMS targets
    step4_cmd=${B1N_CODE_DIR}/targeting/B1N_tms_FC_target
    step4_cmd="$step4_cmd ${PREPROC_REST_DIR} ${RECON_ALL_DIR} ${MASK_DIR} ${BETsurf_DIR} ${ROI_out_dir} ${TMS_out_dir} ${reduce_mem_flag}"
    echo $step4_cmd
    eval $step4_cmd
    if [ ! -s $step4_lastoutfile ]; then
        echo "ERROR: Step4 failed! No TMS targets found"
        exit 1
    fi
fi

### Step5. Generate TMS target report
echo "#######################################"
echo "#### Step5. Generate TMS target report"
echo "#######################################"
if [ "$reduce_mem" == true ]; then
    step5_lastoutfile=${TMS_out_dir}/${subname}_${t}/target_results/group_weight/MSHBM_scalp_target_results_LITE/report/B1N_report.pdf
else
    step5_lastoutfile=${TMS_out_dir}/${subname}_${t}/target_results/group_weight/MSHBM_scalp_target_results/report/B1N_report.pdf
fi
if [ "$skip_report" == true ]; then
    if [ -s $step5_lastoutfile ]; then
        echo "TMS target report has been generated. Skip this step."
    else
        echo "ERROR: TMS target report has not been generated. Please run this step."
        echo "TMS target report missing: $step5_lastoutfile"
        exit 1
    fi
else
    step5_cmd=${B1N_CODE_DIR}/targeting/B1N_tms_target_report_pdf
    step5_cmd="$step5_cmd ${PREPROC_REST_DIR} ${RECON_ALL_DIR} ${MASK_DIR} ${BETsurf_DIR} ${ROI_out_dir} ${TMS_out_dir} ${reduce_mem_flag}"
    echo $step5_cmd
    eval $step5_cmd

    source activate CBIG_py3
    python3 ${B1N_CODE_DIR}/targeting/B1N_report.py \
    --patient_name "$patient_info_name" \
    --nric "$patient_info_nric" \
    --gender "$patient_info_gender" \
    --dob "$patient_info_dob" \
    --institution_name "$institution_name" \
    --account_number "$account_number" \
    --license_number "$license_number" \
    --subname "$subname" \
    --timepoint $t \
    --groupname "$groupname" \
    --reducemem $reduce_mem_flag
    source deactivate

    if [ ! -s $step5_lastoutfile ]; then
        echo "ERROR: Step5 failed! No TMS target report found"
        exit 1
    fi
fi






