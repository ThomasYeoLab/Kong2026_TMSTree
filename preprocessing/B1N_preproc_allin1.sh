#/bin/bash
# This is a wrapper script to preprcoess a B1N subject at a timepoint
#
# This script takes inputs:
# 1. subname: the subject name
# 2. t: the timepoint
# 3. FD: the FD threshold
# 4. DVARS: the DVARS threshold
#
# pass the inputs to the script
# -s: the subject name
# -t: the timepoint
# -f: the framewise displacement threshold
# -d: the DVARS threshold
# if -f and -d are not specified, the default values will be used
#

while getopts "s:t:f:d:g:" opt; do
  case $opt in
    s) subname="$OPTARG"
    ;;
    t) t="$OPTARG"
    ;;
    f) FD="$OPTARG"
    ;;
    d) DVARS="$OPTARG"
    ;;
    g) groupname="$OPTARG"
    ;;
    \?) echo "Usage: cmd [-s] [-t] [-f] [-d] [-g]"
    ;;
  esac
done

if [ -z "$FD" ]; then
  FD=0.2
fi

if [ -z "$DVARS" ]; then
  DVARS=50
fi

if [ -z "$groupname" ]; then
  groupname="B1N"
fi

### Set up the paths
# B1N_CODE_DIR: the directory where the B1N scripts are stored
B1N_CODE_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts
# NIFTI_DIR: the directory where the converted NIFTI files are stored
NIFTI_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Raw/NIFTI/${subname}/${subname}_${t}
# RECON_ALL_DIR: the directory where the recon-all output is stored
RECON_ALL_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Preproc/RECON_ALL/${subname}/${subname}_${t}
# PREPROC_REST_DIR: the directory where the preprocessed resting state data is stored
PREPROC_REST_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Preproc/PREPROC_REST/${subname}/${subname}_${t}
# CONFIG_FILE: the configuration file for the resting state preprocessing
CONFIG_FILE="/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/configFD${FD}DVARS${DVARS}.txt"
# FMRINII_DIR: the directory where the fmrinii scripts are stored. This is for the resting state preprocessing
FMRINII_DIR="/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Preproc/PREPROC_REST/scripts/fmrinii"
# MASK_DIR: the directory where the gray matter masks and loose masks are stored 
MASK_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Preproc/REST_masks/${subname}/${subname}_${t}
# BETsurf_DIR: the directory where the skull mesh output is stored
BETsurf_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Preproc/BETsurf/${subname}/${subname}_${t}
### run recon-all
echo "Running recon-all ..."
reconall_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_reconall.sh
cmd="$reconall_cmd -n $NIFTI_DIR -r $RECON_ALL_DIR"
echo $cmd
eval $cmd

### run resting state preprocessing
echo "Running resting state preprocessing ..."
preproc_rest_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_rest.sh
cmd="$preproc_rest_cmd -n $NIFTI_DIR -r $RECON_ALL_DIR -p $PREPROC_REST_DIR -c $CONFIG_FILE -f $FMRINII_DIR"
echo $cmd
eval $cmd

### project preprocessed functional data to T1 space
echo "Projecting preprocessed functional data to T1 space ..."
preproc_fun2T1_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_func2T1.sh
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
    echo "Projecting run $nrun to T1 space ..."
    cmd="$preproc_fun2T1_cmd -p $PREPROC_REST_DIR -r $RECON_ALL_DIR -m $MASK_DIR -u $nrun -h $sm"
    echo $cmd
    eval $cmd
done

### extract the scalp surface
preproc_bet_cmd=$B1N_CODE_DIR/preprocessing/B1N_preproc_BETsurf.sh
cmd="$preproc_bet_cmd -r $RECON_ALL_DIR -b $BETsurf_DIR"
echo $cmd
eval $cmd