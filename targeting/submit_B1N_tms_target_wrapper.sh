#/bin/bash
# This is a wrapper script to submit the a single job to identify TMS target for a B1N subject at a timepoint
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

while getopts "g:s:t:f:d:" opt; do
  case $opt in
    g) groupname="$OPTARG"
    ;;
    s) subname="$OPTARG"
    ;;
    t) t="$OPTARG"
    ;;
    f) FD="$OPTARG"
    ;;
    d) DVARS="$OPTARG"
    ;;
    \?) echo "Usage: cmd [-g] [-s] [-t] [-f] [-d]"
    ;;
  esac
done

if [ -z "$FD" ]; then
  FD=0.2
fi

if [ -z "$DVARS" ]; then
  DVARS=50
fi

set_env_cmd="source /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts/config/config.sh"

# LOG_DIR: the directory where the logs are stored
LOG_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/TMS_results/logs/${subname}/${subname}_${t}

if [ ! -d $LOG_DIR ]; then
  mkdir -p $LOG_DIR
fi

cmd="$set_env_cmd; cd /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts/targeting;"
cmd="$cmd matlab -nosplash -nodisplay -nodesktop -r "
cmd="$cmd \"clear;clc;close all;B1N_tms_target_wrapper \
$groupname $subname $t $FD $DVARS; exit; \" "
cmd="$cmd | tee -a $LOG_DIR/tms_target"

$CBIG_CODE_DIR/setup/CBIG_pbsubmit -cmd "${cmd}" -walltime 10:00:00 -mem 80G -name "${subname}" -ncpus 4




