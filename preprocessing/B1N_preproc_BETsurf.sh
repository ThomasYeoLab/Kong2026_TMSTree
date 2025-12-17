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
BET_param=0.5
while getopts "r:b:a:" opt; do
    case $opt in
        r) RECON_ALL_DIR="$OPTARG"
        ;;
        b) BETsurf_DIR="$OPTARG"
        ;;
        a) BET_param="$OPTARG"
        ;;
        \?) echo "Usage: cmd [-r] [-b] [-a]"
        ;;
    esac
done


if [ ! -d $BETsurf_DIR ]; then
    mkdir -p $BETsurf_DIR
else #remove
    rm -rf $BETsurf_DIR/*
fi
orig_nii=$RECON_ALL_DIR/mri/orig.mgz
mri_convert $orig_nii ${BETsurf_DIR}/orig.nii.gz
orig_nii=${BETsurf_DIR}/orig.nii.gz
# assign orig_nii to the first file in the directory
orig_nii=$(ls $orig_nii | head -n 1)

orig_bet=${BETsurf_DIR}/orig_bet.nii.gz
outskin_mesh=${BETsurf_DIR}/orig_bet_outskin_mesh.nii.gz

if [ ! -f $outskin_mesh ]; then
    bet $orig_nii $orig_bet -A -f $BET_param
fi

