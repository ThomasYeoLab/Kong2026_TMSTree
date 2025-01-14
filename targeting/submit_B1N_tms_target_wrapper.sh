#/bin/bash
# This is a wrapper script to submit the a single job to identify TMS target for a B1N subject at a timepoint
#
# This script takes inputs:
# -s: subname, the subject name
# -t: the timepoint, default is t0
# -f: FD, the FD threshold, default is 0.2
# -d: DVARS, the DVARS threshold, default is 50
# -g: groupname, the group name, default is B1N
# -c: config file, the configuration file for the resting state preprocessing,
#     default is $B1N_LIB_DIR/config/TMR_configFD0.2DVARS50.txt
# -skip-MNI2T1: skip the step of projecting MNI ROIs to T1 space
# -skip-MSHBM: skip the step of generating personalized parcellations
# -skip-FC: skip the step of generating individual SGC FC map
# -skip-target: skip the step of identifying TMS targets
# -reduce-mem: reduce memory usage by performing the analysis in T2 space

# Default values for parameters
subname=""
t="t0"
FD="0.2"
DVARS="50"
groupname="B1N"
CONFIG_FILE="$B1N_LIB_DIR/config/TMR_configFD0.2DVARS50.txt"
skip_MNI2T1=false
skip_MSHBM=false
skip_FC=false
skip_target=false
reduce_mem=false

# Function to display usage
usage() {
    echo "Usage: $0 -s <subname> [-t <timepoint>] [-f <FD>] [-d <DVARS>] [-g <groupname>] [-c <config file>] [--skip-MNI2T1] [--skip-MSHBM] [--skip-FC] [--skip-target] [--reduce-mem]"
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
fi

source $B1N_CODE_DIR/config/config.sh

# LOG_DIR: the directory where the logs are stored
LOG_DIR=${B1N_OUT_DIR}/${groupname}/TMS_results/logs/${subname}/${subname}_${t}

if [ ! -d $LOG_DIR ]; then
  mkdir -p $LOG_DIR
fi

mem_requested=80G
ncups=4
cmd="sh ${B1N_CODE_DIR}/targeting/B1N_tms_target_wrapper.sh \
-g \"$groupname\" -s $subname -t $t -f $FD -d $DVARS"
if [ "$skip_MNI2T1" = true ]; then
    cmd="$cmd --skip-MNI2T1"
fi
if [ "$skip_MSHBM" = true ]; then
    cmd="$cmd --skip-MSHBM"
fi
if [ "$skip_FC" = true ]; then
    cmd="$cmd --skip-FC"
    mem_requested=16G
    ncpus=1
fi
if [ "$skip_target" = true ]; then
    cmd="$cmd --skip-target"
fi
if [ "$reduce_mem" = true ]; then
    cmd="$cmd --reduce-mem"
    mem_requested=16G
    ncpus=1
fi

cmd="$cmd | tee -a $LOG_DIR/tms_target_${reduce_mem}"

$CBIG_CODE_DIR/setup/CBIG_pbsubmit -cmd "${cmd}" -walltime 10:00:00 -mem $mem_requested -name "${subname}" -ncpus $ncpus -joberr "${LOG_DIR}/tms_target_${reduce_mem}.err" -jobout "${LOG_DIR}/tms_target_${reduce_mem}.out"




