#/bin/bash
# This script is used to project the preprocessed resting state data to the T1 space
# The script will then smooth the data in the T1 space and create masks
# The output will be saved in the PREPROC_REST directory
#
# The inputs to the script are:
# 1. PREPROC_REST_DIR: the directory where the preprocessed resting state data is stored
# 2. RECON_ALL_DIR: the directory where the recon-all output is stored
# 3. MASK_DIR: the directory where the masks will be stored
# 4. nrun: the run number, i.e. 001
# 5. sm: the smoothing kernel size, i.e. 4
# 6. FD: the framewise displacement threshold
# 7. DVARS: the DVARS threshold
#
# pass the inputs to the script
# -p: the directory where the preprocessed resting state data is stored
# -r: the directory where the recon-all output is stored
# -m: the directory where the masks will be stored
# -u: the run number
# -h: the smoothing kernel size
# -f: the framewise displacement threshold
# -d: the DVARS threshold
#
# optional flag:
# --reduce-mem: reduce memory usage by performing the analysis in T2 space

# Default values for parameters
PREPROC_REST_DIR=""
RECON_ALL_DIR=""
MASK_DIR=""
nrun=""
sm="4"
FD="0.2"
DVARS="50"
reduce_mem=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        -p)
            PREPROC_REST_DIR="$2"
            shift 2
            ;;
        -r)
            RECON_ALL_DIR="$2"
            shift 2
            ;;
        -m)
            MASK_DIR="$2"
            shift 2
            ;;
        -u)
            nrun="$2"
            shift 2
            ;;
        -h)
            sm="$2"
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
        --reduce-mem)
            reduce_mem=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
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

# extract subject name and recon-all parent directory
subname=$(basename $PREPROC_REST_DIR)
ANAT_DIR=$(dirname $RECON_ALL_DIR)

if [ ! -d $MASK_DIR ]; then
    mkdir -p $MASK_DIR
fi

# create masks in T1 space
echo "creating masks for $subname $nrun"
mask_file=$RECON_ALL_DIR/mri/brainmask.mgz

# create loosebrain mask and gm mask
if [ ! -f $MASK_DIR/loosebrainmask.bin.nii.gz ]; then
    mri_binarize --i $mask_file --o $MASK_DIR/loosebrainmask.bin.nii.gz --dilate 2 --min .0001
fi
if [ ! -f $MASK_DIR/gm_mask.bin.nii.gz ]; then
    mri_binarize --i $RECON_ALL_DIR/mri/aparc+aseg.mgz --match 2 41 77 251 252 253 254 255 7 46 4 5 14 43 44 15 72 31 63 0 24 --inv --o $MASK_DIR/gm_mask.bin.nii.gz
fi

# if reduce_mem is true, perform the analysis in T2 space else perform the analysis in T1 space
if [ "$reduce_mem" = false ]; then

    # project to T1
    echo "projecting to T1 for $subname $nrun"

    input="$PREPROC_REST_DIR/bold/${nrun}/${subname}_bld${nrun}_*_FDRMS${FD}_DVARS${DVARS}_bp_0.009_0.08.nii.gz"
    target="$RECON_ALL_DIR/mri/brainmask.mgz"
    reg_file="$PREPROC_REST_DIR/bold/${nrun}/${subname}_bld${nrun}_*_reg.dat"
    # check if all the files exist and assign them to the variables
    if [ ! -f $input ]; then
        echo "input file does not exist"
        exit 1
    else
        input=$(ls $input)
        outputT1="${input%.nii.gz}_T1.nii.gz"
    fi
    if [ ! -f $target ]; then
        echo "target file does not exist"
        exit 1
    fi
    if [ ! -f $reg_file ]; then
        echo "reg file does not exist"
        exit 1
    else
        reg_file=$(ls $reg_file)
    fi

    mri_vol2vol --mov $input --targ $target --o $outputT1 --reg $reg_file --interp trilin

    # perform smoothing in T1
    echo "smoothing in T1 for $subname $nrun"
    std=$(awk "BEGIN {print ${sm}/2.35482}")
    output="${outputT1%.nii.gz}_sm${sm}.nii.gz"
    if [ ! -f $output ]; then
        fslmaths $outputT1 -s $std $output
    fi

    # apply loosebrain mask for smoothed data in T1
    echo "applying loosebrain mask for $subname $nrun"
    outputfinal="${output%.nii.gz}_loosemask.nii.gz"
    finalmask="$MASK_DIR/loosebrainmask.bin.nii.gz"

    fslmaths $output -mas ${finalmask} $outputfinal

    if [ -f $outputfinal ]; then
        rm $output
    fi
else
    echo "!!! reduce memory option is enabled !!!"
    # smoothing in T2
    echo "smoothing in T2 for $subname $nrun"
    input="$PREPROC_REST_DIR/bold/${nrun}/${subname}_bld${nrun}_*_FDRMS${FD}_DVARS${DVARS}_bp_0.009_0.08.nii.gz"
    # sm will be sm+2
    #sm=$(($sm+2))
    std=$(awk "BEGIN {print ${sm}/2.35482}")
    input=$(ls $input)
    output="${input%.nii.gz}_sm${sm}.nii.gz"
    if [ ! -f $output ]; then
        fslmaths $input -s $std $output
    fi

    # create masks in T2 space
    echo "creating loosebrain mask for $subname $nrun in T2"
    reg_file="$PREPROC_REST_DIR/bold/${nrun}/${subname}_bld${nrun}_*_reg.dat"
    mri_vol2vol --mov $input --targ $mask_file --o $MASK_DIR/loosebrainmask_${nrun}_T2.nii.gz  --reg $reg_file --inv --interp trilin
    mri_binarize --i $MASK_DIR/loosebrainmask_${nrun}_T2.nii.gz --o $MASK_DIR/loosebrainmask_${nrun}_T2.bin.nii.gz --dilate 2 --min .0001

    echo "creating gm mask for $subname $nrun in T2"
    mri_vol2vol --mov $input --targ $MASK_DIR/gm_mask.bin.nii.gz --o $MASK_DIR/gm_mask_${nrun}_T2.bin.nii.gz --reg $reg_file --inv --interp nearest

    # apply loosebrain mask for smoothed data in T2
    echo "applying loosebrain mask for $subname $nrun in T2"
    outputfinal="${output%.nii.gz}_loosemask.nii.gz"
    finalmask="$MASK_DIR/loosebrainmask_${nrun}_T2.bin.nii.gz"

    fslmaths $output -mas ${finalmask} $outputfinal

    if [ -f $outputfinal ]; then
        rm $output
    fi
fi
