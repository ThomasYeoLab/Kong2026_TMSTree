#/bin/bash
# This is a wrapper script to submit the a single job to preprocess a B1N subject at a timepoint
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
groupname="B1N"
CONFIG_FILE="$B1N_LIB_DIR/lib_data/config/TMR_configFD0.2DVARS50.txt"
skip_preproc_T1=false
skip_preproc_fMRI=false
skip_func2T1=false
skip_BETsurf=false
reduce_mem=false

# Function to display usage
usage() {
    echo "Usage: $0 -s <subname> [-t <timepoint>] [-f <FD>] [-d <DVARS>] [-g <groupname>] [-c <config file>] [--skip-preproc-T1] [--skip-preproc-fMRI] [--skip-func2T1] [--skip-BETsurf] [--reduce-mem]"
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

source $B1N_CODE_DIR/config/config.sh

# LOG_DIR: the directory where the logs are stored
LOG_DIR=${B1N_OUT_DIR}/${groupname}/Preproc/logs/${subname}/${subname}_${t}

if [ ! -d $LOG_DIR ]; then
  mkdir -p $LOG_DIR
fi

mem_requested=150G
ncpus=4
cmd="sh ${B1N_CODE_DIR}/preprocessing/B1N_preproc_allin1.sh -s $subname -t $t -f $FD -d $DVARS -g \"${groupname}\" -c ${CONFIG_FILE}"
if [ "$skip_preproc_T1" = true ]; then
    cmd="$cmd --skip-preproc-T1"
fi
if [ "$skip_preproc_fMRI" = true ]; then
    cmd="$cmd --skip-preproc-fMRI"
fi
if [ "$skip_func2T1" = true ]; then
    cmd="$cmd --skip-func2T1"
    mem_requested=32G
    ncpus=1
fi
if [ "$skip_BETsurf" = true ]; then
    cmd="$cmd --skip-BETsurf"
fi
if [ "$reduce_mem" = true ]; then
    cmd="$cmd --reduce-mem"
    mem_requested=32G
    ncpus=1
fi
$CBIG_CODE_DIR/setup/CBIG_pbsubmit -cmd "${cmd}" -walltime 40:00:00 -mem $mem_requested -ncpus $ncpus -name "${subname}_${t}" -joberr "${LOG_DIR}/preproc_allin1_${reduce_mem}.err" -jobout "${LOG_DIR}/preproc_allin1_${reduce_mem}.out"
