#/bin/bash
# This script is used to project the group SGC FC map and DLPFC and SGC MNI ROIs to the T1 space
# The script will then mask out the DLPFC and apply gray matter mask to the SGC FC map
#
# The inputs to the script are:
# 1. recon-all directory: the directory where the recon-all output is stored
# 2. preprocessed resting state directory: the directory where the preprocessed resting state data is stored
# 3. Mask directory: the directory where the masks will be stored
# 4. ROI output directory: the directory where the projected ROIs will be stored
# 5. FC output directory: the directory where the projected FC map will be stored
# 6. DLPFC MNI ROI: the DLPFC MNI ROI in 2mm space
# 7. SGC MNI ROI: the SGC MNI ROI in 2mm space
# 8. group-level SGC FC map: the group average SGC FC map in MNI space
#
# pass the inputs to the script
# -recon-all: the directory where the recon-all output is stored. 
#             Subject name will be assumed to be the last directory in the path.
# -preproc-rest: the directory where the preprocessed resting state data is stored
# -mask: the directory where the masks will be stored
# -roi-out: the directory where the projected ROIs will be stored
# -fc-out: the directory where the projected FC map will be stored
# -DLPFC-MNI2mm: the DLPFC MNI ROI in 2mm space
# -SGC-MNI2mm: the SGC MNI ROI in 2mm space
# -SGC-FC-map: the group average SGC FC map in MNI space
#
# Written by Ru(by) Kong and CBIG under CBIG TMS license

# parse inputs
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -recon-all) RECON_ALL_DIR="$2"; shift ;;
        -preproc-rest) PREPROC_REST_DIR="$2"; shift ;;
        -mask) MASK_DIR="$2"; shift ;;
        -roi-out) ROI_out_dir="$2"; shift ;;
        -fc-out) FC_out_dir="$2"; shift ;;
        -DLPFC-MNI2mm) DLPFC_MNI2mm="$2"; shift ;;
        -SGC-MNI2mm) SGC_MNI2mm="$2"; shift ;;
        -SGC-FC-map) SGC_FC_map="$2"; shift ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

#MNI2mm template
MNI2mm_template="${FSL_DIR}/data/standard/MNI152_T1_2mm_brain.nii.gz"

#extract subject name and recon-all parent directory
subname=$(basename $RECON_ALL_DIR)
ANAT_DIR=$(dirname $RECON_ALL_DIR)

if [ ! -d $ROI_out_dir ]; then
    mkdir -p $ROI_out_dir
fi
if [ ! -d $FC_out_dir ]; then
    mkdir -p $FC_out_dir
fi

volfolder="$PREPROC_REST_DIR/vol"
mri_nii=$volfolder/norm.nii.gz
warp_prefix=norm_MNI1mm

echo "perform ANTsRegistration to project DLPFC SGC MNI ROIs to T1"
CBIG_antsApplyReg_vol2vol.sh -i $DLPFC_MNI2mm -r $mri_nii -w $warp_prefix -p DLPFC_ROI_${subname}_T1 -d $volfolder -o $ROI_out_dir -t NearestNeighbor -s inverse
CBIG_antsApplyReg_vol2vol.sh -i $SGC_MNI2mm -r $mri_nii -w $warp_prefix -p SGC_ROI_${subname}_T1 -d $volfolder -o $ROI_out_dir -t NearestNeighbor -s inverse

if [ -f $ROI_out_dir/DLPFC_ROI_${subname}_T1.nii.gz ]; then
    echo "DLPFC_ROI_${subname}_T1.nii.gz done."
else
    echo "DLPFC_ROI_${subname}_T1.nii.gz does not exist. Fail!"
    exit 1
fi
if [ -f $ROI_out_dir/SGC_ROI_${subname}_T1.nii.gz ]; then
    echo "SGC_ROI_${subname}_T1.nii.gz done."
else
    echo "SGC_ROI_${subname}_T1.nii.gz does not exist. Fail!"
    exit 1
fi

echo "perform ANTsRegistration to project group SGC FC map to T1"
CBIG_antsApplyReg_vol2vol.sh -i $SGC_FC_map -r $mri_nii -w $warp_prefix -p SGC_FC_${subname}_T1 -d $volfolder -o $FC_out_dir -t Linear -s inverse

if [ -f $FC_out_dir/SGC_FC_${subname}_T1.nii.gz ]; then
    echo "SGC_FC_${subname}_T1.nii.gz done."
else
    echo "SGC_FC_${subname}_T1.nii.gz does not exist. Fail!"
    exit 1
fi


# DLPFC ROI is 1
DLPFC_ROI_T1=$ROI_out_dir/DLPFC_ROI_${subname}_T1.nii.gz
SGC_ROI_T1=$ROI_out_dir/SGC_ROI_${subname}_T1.nii.gz
SGC_FC_T1=$FC_out_dir/SGC_FC_${subname}_T1.nii.gz

# Project ROIs to surface. This is for visualization purpose.
# The surface files won't be used to derive the final results.
# Use the first run for simplicity
nrun=001
regfile="$PREPROC_REST_DIR/bold/${nrun}/${subname}_bld${nrun}_rest_skip4_mc_me_reg.dat"
cmd="mri_vol2surf --mov ${DLPFC_ROI_T1} --regheader ${subname} --hemi lh --projfrac 0.5 --trgsubject ${subname} --o $ROI_out_dir/lh.DLPFC_ROI_${subname}_T1.nii.gz --sd $ANAT_DIR --reshape --interp nearest"
echo $cmd
eval $cmd
cmd="mri_vol2surf --mov ${DLPFC_ROI_T1} --regheader ${subname} --hemi rh --projfrac 0.5 --trgsubject ${subname} --o $ROI_out_dir/rh.DLPFC_ROI_${subname}_T1.nii.gz --sd $ANAT_DIR --reshape --interp nearest"
echo $cmd
eval $cmd

# Gray matter is 1
gm_mask_T1=$MASK_DIR/gm_mask.bin.nii.gz

#outfile
SGC_FC_T1_mask=$FC_out_dir/SGC_FC_${subname}_T1_exclude_DLPFC_GMonly.nii.gz
inv_DLPFC=$FC_out_dir/inv_DLPFC_T1.nii.gz

echo "mask out DLPFC and apply gray matter mask"
# inverse the DLPFC mask to exclude the DLPFC
fslmaths $DLPFC_ROI_T1 -mul -1 -add 1 $inv_DLPFC
fslmaths $SGC_FC_T1 -mul $inv_DLPFC $SGC_FC_T1_mask
# apply gray matter mask
fslmaths $SGC_FC_T1_mask -mul $gm_mask_T1 $SGC_FC_T1_mask
rm $inv_DLPFC
if [ -f $SGC_FC_T1_mask ]; then
    echo "SGC_FC_${subname}_T1_exclude_DLPFC_GMonly.nii.gz done."
else
    echo "SGC_FC_${subname}_T1_exclude_DLPFC_GMonly.nii.gz does not exist. Fail!"
    exit 1
fi

# reduce memory option
echo "For purpose of reducing memory, project from T1 to T2"
# T2 space
# check how many runs are there
BOLD_remain=$PREPROC_REST_DIR/logs/${subname}.bold
# BOLD_remain only has 1 row and multiple columns
# check if BOLD_remain is empty
if [ ! -s $BOLD_remain ]; then
    echo "No BOLD files found after preprocessing"
    exit 1
fi
# assign the first row of BOLD_remain to BOLD_runs
BOLD_runs=$(awk 'NR==1' $BOLD_remain)
for nrun in $BOLD_runs; do
    gm_mask_T2=$MASK_DIR/gm_mask_${nrun}_T2.bin.nii.gz
    SGC_FC_T2=$FC_out_dir/SGC_FC_${subname}_${nrun}_T2.nii.gz
    DLPFC_ROI_T2=$ROI_out_dir/DLPFC_ROI_${subname}_${nrun}_T2.nii.gz
    SGC_ROI_T2=$ROI_out_dir/SGC_ROI_${subname}_${nrun}_T2.nii.gz

    # Project ROIs and SGC FC map from T1 to T2 space. This is for reduce memory option
    echo "projecting from T1 to T2 for $subname $nrun"
    reg_file="$PREPROC_REST_DIR/bold/${nrun}/${subname}_bld${nrun}_*_reg.dat"
    mri_vol2vol --mov $gm_mask_T2 --targ $SGC_FC_T1 --o $SGC_FC_T2 --reg $reg_file --inv --interp trilin
    mri_vol2vol --mov $gm_mask_T2 --targ $DLPFC_ROI_T1 --o $DLPFC_ROI_T2 --reg $reg_file --inv --interp nearest
    mri_vol2vol --mov $gm_mask_T2 --targ $SGC_ROI_T1 --o $SGC_ROI_T2 --reg $reg_file --inv --interp nearest

    SGC_FC_T2_mask=$FC_out_dir/SGC_FC_${subname}_${nrun}_T2_exclude_DLPFC_GMonly.nii.gz
    inv_DLPFC=$FC_out_dir/inv_DLPFC_${nrun}_T2.nii.gz

    echo "mask out DLPFC and apply gray matter mask for T2"
    # inverse the DLPFC mask to exclude the DLPFC
    fslmaths $DLPFC_ROI_T2 -mul -1 -add 1 $inv_DLPFC
    fslmaths $SGC_FC_T2 -mul $inv_DLPFC $SGC_FC_T2_mask
    # apply gray matter mask
    fslmaths $SGC_FC_T2_mask -mul $gm_mask_T2 $SGC_FC_T2_mask
    rm $inv_DLPFC
    if [ -f $SGC_FC_T2_mask ]; then
        echo "SGC_FC_${subname}_${nrun}_T2_exclude_DLPFC_GMonly.nii.gz done."
    else
        echo "SGC_FC_${subname}_${nrun}_T2_exclude_DLPFC_GMonly.nii.gz does not exist. Fail!"
        exit 1
    fi
done