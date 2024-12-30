#/bin/bash
# This script is used to preprocess resting state data for a single subject
# It assumes that the subject's anatomical data has been processed using recon-all
# and the resting state data has been converted to nifti format
# The script will generate a list of nifti files for each run and then preprocess the data
# The output will be saved in the PREPROC_REST directory
#
# The inputs to the script are:
# 1. NIIFTI_DIR: the directory where the nifti files are stored
# 2. RECON_ALL_DIR: the directory where the recon-all output is stored
# 3. PREPROC_REST_DIR: the directory where the preprocessed resting state data will be stored
# 4. CONFIG_FILE: the configuration file for the preprocessing
# 5. FMRINII_DIR: the directory where the fmrinii files will be stored
#
# pass the inputs to the script
# -n: the directory where the nifti files are stored
# -r: the directory where the recon-all output is stored
# -p: the directory where the preprocessed resting state data will be stored
# -c: the configuration file for the preprocessing
# -f: the directory where the fmrinii files will be stored
#
while getopts "n:r:p:c:f:" opt; do
    case $opt in
        n) NIFTI_DIR="$OPTARG"
        ;;
        r) RECON_ALL_DIR="$OPTARG"
        ;;
        p) PREPROC_REST_DIR="$OPTARG"
        ;;
        c) CONFIG_FILE="$OPTARG"
        ;;
        f) FMRINII_DIR="$OPTARG"
        ;;
        \?) echo "Usage: cmd [-n] [-r] [-p] [-c] [-f]"
        ;;
    esac
done

source $B1N_CODE_DIR/config/config.sh

# check if CBIG_CODE_DIR is pointed to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.33.0-An2024_DeepResBat
if [[ "$CBIG_CODE_DIR" == *"CBIG-0.33.0-An2024_DeepResBat"* ]]; then
    echo "Current CBIG repo is using the correct version: CBIG-0.33.0-An2024_DeepResBat"
else
    echo "CBIG repo is not using the correct version: CBIG-0.33.0-An2024_DeepResBat"
    exit 1
fi
CBIG_MATLAB_RUNTIME_UTIL="$CBIG_CODE_DIR/stable_projects/preprocessing/CBIG_fMRI_Preproc2016/matlab_runtime/utilities"

# extract subject name and recon-all parent directory
subname=$(basename $RECON_ALL_DIR)
ANAT_DIR=$(dirname $RECON_ALL_DIR)

# generate fmri nifti file list
if [ -f $FMRINII_DIR/fmrinii_${subname}.txt ]; then
    rm $FMRINII_DIR/fmrinii_${subname}.txt
else
    if [ ! -d $FMRINII_DIR ]; then
        mkdir -p $FMRINII_DIR
    fi
fi

# check number of runs by cheking REST* directories
num_runs=$(ls -d $NIFTI_DIR/REST* | wc -l)
# recursively find all nifti files in the REST* directories
if [ $num_runs -eq 0 ]; then
    echo "No resting state data found"
    exit 1
fi
for i in $(seq 1 $num_runs); do
    run_path=$(ls -d $NIFTI_DIR/REST${i}/*nii.gz | tr '\n' ' ')
    echo "$(printf "%03d" $i) $run_path" >> $FMRINII_DIR/fmrinii_${subname}.txt
done

# preprocess resting state data
preproc_cmd=$CBIG_CODE_DIR/stable_projects/preprocessing/CBIG_fMRI_Preproc2016/CBIG_preproc_fMRI_preprocess.csh
source activate CBIG_py3
csh $preproc_cmd -s ${subname} -output_d $(dirname $PREPROC_REST_DIR) -anat_s ${subname} -anat_d ${ANAT_DIR} -fmrinii $FMRINII_DIR/fmrinii_${subname}.txt -config ${CONFIG_FILE} \
-matlab_runtime_util $CBIG_MATLAB_RUNTIME_UTIL
source deactivate
