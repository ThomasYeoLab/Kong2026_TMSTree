#/bin/bash
# This is a wrapper script to preprcoess a B1N subject at a timepoint
#
# This script takes inputs:
# -s: subname, the subject name
# -t: the timepoint, default is t0
# -f: FD, the FD threshold, default is 0.2
# -d: DVARS, the DVARS threshold, default is 50
# -g: groupname, the group name, default is B1N
# -c: config file, the configuration file for the resting state preprocessing,
#     default is $B1N_LIB_DIR/config/TMR_configFD0.2DVARS50.txt
# -skip-preproc-T1: skip the step of processing T1 image using recon-all
# -skip-preproc-fMRI: skip the step of processing fMRI image
# -skip-func2T1: skip the step of projecting processed functional data to T1 space
# -skip-BETsurf: skip the step of obtaining scalp surface mesh using BET
# -reduce-mem: reduce memory usage by performing the analysis in T2 space

# Default values for parameters
subname=""
t="t0"
FD="0.2"
DVARS="50"
BET_param="0.5"
groupname="B1N"
CONFIG_FILE="$B1N_LIB_DIR/lib_data/config/TMR_configFD0.2DVARS50.txt"
PARAMS_CONFIG_FILE="$B1N_CODE_DIR/config/params_config.sh"
skip_preproc_T1=false
skip_preproc_fMRI=false
skip_func2T1=false
skip_BETsurf=false
reduce_mem_flag=""

# Read parameters from params_config.json file if it exists
if [ -f $PARAMS_CONFIG_FILE ]; then
    # check if 
    echo "Reading parameters from params_config.json"
    source $PARAMS_CONFIG_FILE
fi

# Function to display usage
usage() {
    echo "Usage: $0 -s <subname> [-t <timepoint>] [-f <FD>] [-d <DVARS>] [-g <groupname>] [-c <config file>]  [-p <params config file>] [--skip-preproc-T1] [--skip-preproc-fMRI] [--skip-func2T1] [--skip-BETsurf] [--reduce-mem]"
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
        -c)
            CONFIG_FILE="$2"
            shift 2
            ;;
        -p)
            PARAMS_CONFIG_FILE="$2"
            shift 2
            ;;
        --skip-preproc-T1)
            skip_preproc_T1=true
            shift
            ;;
        --skip-preproc-fMRI)
            skip_preproc_fMRI=true
            shift
            ;;
        --skip-func2T1)
            skip_func2T1=true
            shift
            ;;
        --skip-BETsurf)
            skip_BETsurf=true
            shift
            ;;
        --reduce-mem)
            reduce_mem_flag="--reduce-mem"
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

# Print the parsed inputs for verification
echo "Subject Name: $subname"
echo "Timepoint: $t"
echo "FD Threshold: $FD"
echo "DVARS Threshold: $DVARS"
echo "Group Name: $groupname"
echo "Configuration File: $CONFIG_FILE"
echo "Skip Preprocessing T1: $skip_preproc_T1"
echo "Skip Preprocessing fMRI: $skip_preproc_fMRI"
echo "Skip Functional-to-T1 Projection: $skip_func2T1"
echo "Skip BET Surface Mesh: $skip_BETsurf"
echo "Reduce Memory Flag: $reduce_mem_flag"


source $B1N_CODE_DIR/config/config.sh


### Prepare the paths

# NIFTI_DIR: the directory where the converted NIFTI files are stored
NIFTI_DIR=${B1N_OUT_DIR}/${groupname}/Raw/NIFTI/${subname}/${subname}_${t}
# RECON_ALL_DIR: the directory where the recon-all output is stored
RECON_ALL_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/RECON_ALL/${subname}/${subname}_${t}
# PREPROC_REST_DIR: the directory where the preprocessed resting state data is stored
PREPROC_REST_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/PREPROC_REST/${subname}/${subname}_${t}
# QUICKQC_DIR: the directory where the quickqc output is stored
QUICKQC_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/QUICKQC/${subname}/${subname}_${t}
# FMRINII_DIR: the directory where the fmrinii scripts are stored. This is for the resting state preprocessing
FMRINII_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/PREPROC_REST/scripts/fmrinii
# MASK_DIR: the directory where the gray matter masks and loose masks are stored 
MASK_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/REST_masks/${subname}/${subname}_${t}
# BETsurf_DIR: the directory where the skull mesh output is stored
BETsurf_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/BETsurf/${subname}/${subname}_${t}

### Step1. Processing T1 image using recon-all
echo "#######################################"
echo "#### Step1. Processing T1 image"
echo "#######################################"

# if skip_preproc_T1 is false, run recon-all
# if not, check if the log file contains "finished without error" and proceed
if [ "$skip_preproc_T1" = true ]; then
    reconall_log_file="$RECON_ALL_DIR/scripts/recon-all-status.log"
    # Check if the log file exists
    if [ ! -f $reconall_log_file ]; then
        echo "Log file: $reconall_log_file missing"
        echo "Error: The log file does not exist."
        exit 1
    else
        # Read the last line of the log file
        reconall_last_line=$(tail -n 1 "$reconall_log_file")
        if [[ "$reconall_last_line" == *"finished without error"* ]]; then
            echo "Reconall has already been run. Skip this step. Proceeding..."
        else
            echo "The last line of the log file: $reconall_last_line"
            echo "Log file: $reconall_log_file"
            echo "Error: The log does not indicate successful completion of reconall."
            exit 1
        fi
    fi
else
    # run recon-all
    echo "Running recon-all ..."
    reconall_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_reconall.sh
    reconall_cmd="$reconall_cmd -n $NIFTI_DIR -r $RECON_ALL_DIR"
    echo $reconall_cmd
    eval $reconall_cmd

    reconall_log_file="$RECON_ALL_DIR/scripts/recon-all-status.log"
    # Check if the log file exists
    if [ ! -f $reconall_log_file ]; then
        echo "Log file: $reconall_log_file missing"
        echo "Error: The log file does not exist."
        exit 1
    else
        # Read the last line of the log file
        reconall_last_line=$(tail -n 1 "$reconall_log_file")
        # Check if it contains "finished without error"
        if [[ "$reconall_last_line" == *"finished without error"* ]]; then
            echo "The process finished without error. Proceeding..."
            # Add your proceed logic here
        else
            echo "The last line of the log file: $reconall_last_line"
            echo "Log file: $reconall_log_file"
            echo "Error: The log does not indicate successful completion of reconall."
            exit 1
        fi
    fi
fi

### Step2. Processing fMRI image
echo "#######################################"
echo "#### Step2. Processing fMRI"
echo "#######################################"

preproc_rest_lastoutfile=$PREPROC_REST_DIR/vol/norm_MNI1mm0GenericAffine.mat
if [ "$skip_preproc_fMRI" = true ]; then
    if [ -f $preproc_rest_lastoutfile ]; then
        echo "Preprocessed resting state data already exists. Skip this step. Proceeding..."
    else
        echo "Last output file: $preproc_rest_lastoutfile missing"
        echo "Warning: The preprocessed resting state data does not exist."
        #exit 1
    fi
else
    # run resting state preprocessing
    echo "Running resting state preprocessing ..."
    preproc_rest_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_rest.sh
    preproc_rest_cmd="$preproc_rest_cmd -n $NIFTI_DIR -r $RECON_ALL_DIR -p $PREPROC_REST_DIR -q $QUICKQC_DIR -c $CONFIG_FILE -f $FMRINII_DIR"
    echo $preproc_rest_cmd
    eval $preproc_rest_cmd

    if [ -f $preproc_rest_lastoutfile ]; then
        echo "The process finished without error. Proceeding..."
        # Obtain FD and DVARS thresholds from files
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
    else
        echo "Last output file: $preproc_rest_lastoutfile"
        echo "Error: The last output file does not exist. The process may not have finished successfully."
        exit 1
    fi
fi

### Step3. Project processed functional data to T1 space
echo "#######################################"
echo "#### Step3. func => T1 space"
echo "#######################################"

sm=4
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
    if [ "$reduce_mem_flag" = "--reduce-mem" ]; then
        sm_reduce=$(($sm+2))
        preproc_fun2T1_lastoutfile="$PREPROC_REST_DIR/bold/$nrun/${subname}_${t}_bld${nrun}_*_sm${sm}_loosemask.nii.gz"
    else
        preproc_fun2T1_lastoutfile="$PREPROC_REST_DIR/bold/$nrun/${subname}_${t}_bld${nrun}_*_T1_sm${sm}_loosemask.nii.gz"
    fi
    if [ "$skip_func2T1" = true ]; then
        if [ -f $preproc_fun2T1_lastoutfile ]; then
            echo "Processed functional data already projected to T1 space. Skip this step. Proceeding..."
        else
            echo "Warning: The processed functional data projected to T1 space does not exist."
            #exit 1
        fi
    else
        echo "Projecting run $nrun to T1 space ..."
        preproc_fun2T1_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_func2T1.sh
        preproc_fun2T1_cmd="$preproc_fun2T1_cmd -p $PREPROC_REST_DIR -r $RECON_ALL_DIR -m $MASK_DIR -u $nrun -h $sm $reduce_mem_flag -f $FD -d $DVARS"
        echo $preproc_fun2T1_cmd
        eval $preproc_fun2T1_cmd
        preproc_fun2T1_cmd=""
        if ls $preproc_fun2T1_lastoutfile 1> /dev/null 2>&1; then
            echo "The process finished without error. Proceeding..."
            # Add your proceed logic here
        else
            echo "Last output file: $preproc_fun2T1_lastoutfile"
            echo "Error: The last output file does not exist. The process may not have finished successfully."
            exit 1
        fi
    fi
done


### Step4. Obtain scalp surface mesh using BET
echo "#######################################"
echo "#### Step4. Extract scalp surface"
echo "#######################################"

preproc_bet_lastoutfile="$BETsurf_DIR/orig_bet_outskin_mesh.nii.gz"
if [ "$skip_BETsurf" = true ]; then
    if [ -f $preproc_bet_lastoutfile ]; then
        echo "Scalp surface mesh already exists. Skip this step. Proceeding..."
    else
        echo "Warning: The scalp surface mesh does not exist."
        #exit 1
    fi
else
    # extract the scalp surface
    preproc_bet_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_BETsurf.sh
    preproc_bet_cmd="$preproc_bet_cmd -r $RECON_ALL_DIR -b $BETsurf_DIR -a $BET_param"
    echo $preproc_bet_cmd
    eval $preproc_bet_cmd
    if [ -f $preproc_bet_lastoutfile ]; then
        echo "The process finished without error."
        # Add your proceed logic here
    else
        echo "Last output file: $preproc_bet_lastoutfile"
        echo "Error: The last output file does not exist. The process may not have finished successfully."
        exit 1
    fi
fi