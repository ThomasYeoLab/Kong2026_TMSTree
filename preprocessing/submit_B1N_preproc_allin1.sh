#/bin/bash
# This is a wrapper script to submit the a single job to preprocess a B1N subject at a timepoint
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
# LOG_DIR: the directory where the logs are stored
LOG_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/${groupname}/Preproc/logs/${subname}/${subname}_${t}

if [ ! -d $LOG_DIR ]; then
  mkdir -p $LOG_DIR
fi

cmd="sh /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts/preprocessing/B1N_preproc_allin1.sh -s $subname -t $t -f $FD -d $DVARS -g ${groupname}"
$CBIG_CODE_DIR/setup/CBIG_pbsubmit -cmd "${cmd}" -walltime 40:00:00 -mem 150G -ncpus 4 -name "${subname}_${t}" -joberr "${LOG_DIR}/preproc_allin1.err" -jobout "${LOG_DIR}/preproc_allin1.out"
