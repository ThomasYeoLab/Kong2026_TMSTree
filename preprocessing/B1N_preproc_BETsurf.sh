#/bin/bash
# This script is use to extract scalp surface from the T1 image
# The output will be saved in the BETsurf_DIR directory
#
# The inputs to the script are:
# 1. NIFTI_DIR: the directory where the remove epill T1 was stored
# 2. BETsurf_DIR: the directory where the scalp surface will be stored
#
# pass the inputs to the script
# -r: the directory where the recon-all output is stored
# -b: the directory where the scalp surface will be stored
#
while getopts "r:b:" opt; do
    case $opt in
        r) RECON_ALL_DIR="$OPTARG"
        ;;
        b) BETsurf_DIR="$OPTARG"
        ;;
        \?) echo "Usage: cmd [-r] [-b]"
        ;;
    esac
done

source /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts/config/config.sh

# check if CBIG_CODE_DIR is pointed to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates
if [ $CBIG_CODE_DIR != "/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates" ]; then
    echo "CBIG_CODE_DIR is not pointed to the right directory"
    exit 1
fi


if [ ! -d $BETsurf_DIR ]; then
    mkdir -p $BETsurf_DIR
fi
orig_nii=$RECON_ALL_DIR/mri/orig.mgz
mri_convert $orig_nii ${BETsurf_DIR}/orig.nii.gz
orig_nii=${BETsurf_DIR}/orig.nii.gz
# assign orig_nii to the first file in the directory
orig_nii=$(ls $orig_nii | head -n 1)

orig_bet=${BETsurf_DIR}/orig_bet.nii.gz
outskin_mesh=${BETsurf_DIR}/orig_bet_outskin_mesh.nii.gz

if [ ! -f $outskin_mesh ]; then
    bet $orig_nii $orig_bet -A
fi

