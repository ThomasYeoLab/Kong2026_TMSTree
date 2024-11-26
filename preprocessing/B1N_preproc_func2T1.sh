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
while getopts "p:r:m:u:h:f:d:" opt; do
    case $opt in
        p) PREPROC_REST_DIR="$OPTARG"
        ;;
        r) RECON_ALL_DIR="$OPTARG"
        ;;
        m) MASK_DIR="$OPTARG"
        ;;
        u) nrun="$OPTARG"
        ;;
        h) sm="$OPTARG"
        ;;
        f) FD="$OPTARG"
        ;;
        d) DVARS="$OPTARG"
        ;;
        \?) echo "Usage: cmd [-p] [-r] [-m] [-u] [-h] [-f] [-d]"
        ;;
    esac
done

if [ -z "$FD" ]; then
  FD=0.2
fi

if [ -z "$DVARS" ]; then
  DVARS=50
fi


source /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts/config/config.sh

# check if CBIG_CODE_DIR is pointed to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates
if [ $CBIG_CODE_DIR != "/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates" ]; then
    echo "CBIG_CODE_DIR is not pointed to the right directory"
    exit 1
fi

# extract subject name and recon-all parent directory
subname=$(basename $RECON_ALL_DIR)
ANAT_DIR=$(dirname $RECON_ALL_DIR)

if [ ! -d $MASK_DIR ]; then
    mkdir -p $MASK_DIR
fi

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

# create masks
echo "creating masks for $subname $nrun"
mask_file=$RECON_ALL_DIR/mri/brainmask.mgz

# create loosebrain mask and gm mask
if [ ! -f $MASK_DIR/loosebrainmask.bin.nii.gz ]; then
    mri_binarize --i $mask_file --o $MASK_DIR/loosebrainmask.bin.nii.gz --dilate 2 --min .0001
fi
if [ ! -f $MASK_DIR/gm_mask.bin.nii.gz ]; then
    mri_binarize --i $RECON_ALL_DIR/mri/aparc+aseg.mgz --match 2 41 77 251 252 253 254 255 7 46 4 5 14 43 44 15 72 31 63 0 24 --inv --o $MASK_DIR/gm_mask.bin.nii.gz
fi

# apply loosebrain mask for smoothed data in T1
echo "applying loosebrain mask for $subname $nrun"
outputfinal="${output%.nii.gz}_loosemask.nii.gz"
finalmask="$MASK_DIR/loosebrainmask.bin.nii.gz"

fslmaths $output -mas ${finalmask} $outputfinal

if [ -f $outputfinal ]; then
    rm $output
fi
