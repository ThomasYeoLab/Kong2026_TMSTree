#/bin/bash
# Convert dicom to nifti and run recon-all for single subject

# This scripts takes inputs:
# 1. DICOM_DIR: the directory where the dicom files are stored
# 2. NIFTI_DIR: the directory where the nifti files will be stored
# 3. RECON_ALL_DIR: the directory where the recon-all output will be stored

# pass the inputs to the script
# -d: the directory where the dicom files are stored
# -n: the directory where the nifti files will be stored
# -r: the directory where the recon-all output will be stored

while getopts "n:r:" opt; do
  case $opt in
    n) NIFTI_DIR="$OPTARG"
    ;;
    r) RECON_ALL_DIR="$OPTARG"
    ;;
    \?) echo "Usage: cmd [-n] [-r]"
    ;;
  esac
done

source /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N/2024_B1N_scripts/config/config.sh

# check if CBIG_CODE_DIR is pointed to the right directory: /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates
if [ $CBIG_CODE_DIR != "/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.29.9-MSHBM_NetworkAreal_Updates" ]; then
    echo "CBIG_CODE_DIR is not pointed to the right directory"
    exit 1
fi

echo "nifti directory is $NIFTI_DIR"
echo "recon-all directory is $RECON_ALL_DIR"

# if the nifti directory T1 does not exist, throw an error
if [ ! -d $NIFTI_DIR/T1 ]; then
    echo "T1 nifti directory does not exist"
    exit 1
else
    # find the T1 nifti file in the T1 nifti directory and assign it to curr_T1_file 
    curr_T1_file=$(find $NIFTI_DIR/T1 -name "*.nii.gz")
    echo "T1 nifti file is $curr_T1_file"
fi


## Deoblique and run recon-all for single scan

# extract RECON_ALL_DIR subject id which will be the last folder of NIFTI_DIR
curr_id=$(basename $RECON_ALL_DIR)
# extract SUBJECTS_DIR which will be the parent folder of RECON_ALL_DIR
export SUBJECTS_DIR=$(dirname $RECON_ALL_DIR)
if [ ! -d $SUBJECTS_DIR ]; then
    mkdir -p $SUBJECTS_DIR
fi

#curr_T1_file=$NIFTI_DIR/T1/t1_mprage_sag_p2_icr_spoiling.nii.gz
#curr_T1_file_do=$NIFTI_DIR/T1/t1_mprage_sag_p2_icr_spoiling_deoblique.nii.gz
curr_T1_file_do=${curr_T1_file} #skip deoblique for now

# deoblique data
#sh $CBIG_CODE_DIR/stable_projects/preprocessing/CBIG_fMRI_Preproc2016/utilities/CBIG_preproc_deoblique.sh -i $curr_T1_file -o $curr_T1_file_do

if [ -f $curr_T1_file_do ]; then
    echo "deoblique success"
    recon-all -i $curr_T1_file_do -subjid ${curr_id} -all
else
    echo "deoblique failed"
fi
