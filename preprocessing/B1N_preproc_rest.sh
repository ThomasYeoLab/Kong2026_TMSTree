#/bin/bash
# This script is used to preprocess resting state data for a single subject
# It assumes that the subject's anatomical data has been processed using recon-all
# and the resting state data has been converted to nifti format
# The script will generate a list of nifti files for each run and then preprocess the data
# The output will be saved in the PREPROC_REST directory
#
# The inputs to the script are:
# 1. NIIFTI_DIR: the directory where the nifti files are stored
# 2. RECON_ALL_DIR: the directory where the recon-all output is stored
# 3. PREPROC_REST_DIR: the directory where the preprocessed resting state data will be stored
# 4. CONFIG_FILE: the configuration file for the preprocessing
# 5. FMRINII_DIR: the directory where the fmrinii files will be stored
#
# pass the inputs to the script
# -n: the directory where the nifti files are stored
# -r: the directory where the recon-all output is stored
# -p: the directory where the preprocessed resting state data will be stored
# -c: the configuration file for the preprocessing
# -f: the directory where the fmrinii files will be stored
#
while getopts "n:r:p:q:c:f:" opt; do
    case $opt in
        n) NIFTI_DIR="$OPTARG"
        ;;
        r) RECON_ALL_DIR="$OPTARG"
        ;;
        p) PREPROC_REST_DIR="$OPTARG"
        ;;
        q) QUICKQC_DIR="$OPTARG"
        ;;
        c) CONFIG_FILE="$OPTARG"
        ;;
        f) FMRINII_DIR="$OPTARG"
        ;;
        \?) echo "Usage: cmd [-n] [-r] [-p] [-q] [-c] [-f]"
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
CBIG_MATLAB_RUNTIME_UTIL="$CBIG_CODE_DIR/stable_projects/preprocessing/CBIG_fMRI_Preproc2016/matlab_runtime/utilities"

# extract subject name and recon-all parent directory
subname=$(basename $RECON_ALL_DIR)
ANAT_DIR=$(dirname $RECON_ALL_DIR)

# generate fmri nifti file list
if [ -f $FMRINII_DIR/fmrinii_${subname}.txt ]; then
    rm $FMRINII_DIR/fmrinii_${subname}.txt
else
    if [ ! -d $FMRINII_DIR ]; then
        mkdir -p $FMRINII_DIR
    fi
fi

# check number of runs by cheking REST* directories
num_runs=$(ls -d $NIFTI_DIR/REST* | wc -l)
# recursively find all nifti files in the REST* directories
if [ $num_runs -eq 0 ]; then
    echo "No resting state data found"
    exit 1
fi
for i in $(seq 1 $num_runs); do
    run_path=$(ls -d $NIFTI_DIR/REST${i}/*nii.gz | tr '\n' ' ')
    echo "$(printf "%03d" $i) $run_path" >> $FMRINII_DIR/fmrinii_${subname}.txt
done

# create a quick QC config file which is the same as the preprocessing config file but keep only the necessary steps for quick QC
# preserve steps before (and include) CBIG_preproc_fslmcflirt_outliers
if [ ! -d $QUICKQC_DIR ]; then
    mkdir -p $QUICKQC_DIR
fi
QC_CONFIG_FILE=${QUICKQC_DIR}/quickQC_config_${subname}.txt
if [ -f $QC_CONFIG_FILE ]; then
    rm $QC_CONFIG_FILE
fi
awk '/CBIG_preproc_fslmcflirt_outliers/ {print; exit} {print}' $CONFIG_FILE > $QC_CONFIG_FILE
# if CONFIG_FILE has "CBIG_preproc_multiecho_denoise", append that line to QC_CONFIG_FILE
if grep -q "CBIG_preproc_multiecho_denoise" $CONFIG_FILE; then
    awk '/CBIG_preproc_multiecho_denoise/ {print; exit}' $CONFIG_FILE >> $QC_CONFIG_FILE
fi

FD_DV=$(awk '/CBIG_preproc_fslmcflirt_outliers/ {
  for (i=1; i<=NF; i++) {
    if ($i=="-FD_th") fd=$(i+1);
    if ($i=="-DV_th") dv=$(i+1);
  }
  print fd, dv;
  exit
}' $CONFIG_FILE)

FD_th=$(echo $FD_DV | awk '{print $1}')
DV_th=$(echo $FD_DV | awk '{print $2}')

# QuickQC resting state data
echo "-----------------------------------------"
echo "Running QuickQC preprocessing for subject ${subname}"
source activate CBIG_py3
preproc_cmd=$CBIG_CODE_DIR/stable_projects/preprocessing/CBIG_fMRI_Preproc2016/CBIG_preproc_fMRI_preprocess.csh
quickqc_cmd="csh $preproc_cmd -s ${subname} -output_d $(dirname $QUICKQC_DIR) -anat_s ${subname} -anat_d ${ANAT_DIR} -fmrinii $FMRINII_DIR/fmrinii_${subname}.txt -config ${QC_CONFIG_FILE} \
-matlab_runtime_util $CBIG_MATLAB_RUNTIME_UTIL"
echo $quickqc_cmd
eval $quickqc_cmd
source deactivate
echo "QuickQC preprocessing completed for subject ${subname}"

# check the Bold numbers
bold_file="$QUICKQC_DIR/logs/${subname}.bold"
# if bold_file is empty, loose the FD DVARS thresholding
if [ -z "$(grep -v '^[[:space:]]*$' "$bold_file")" ]; then
    echo "==> No bold file found in QuickQC preprocessing log for subject ${subname}."
    echo "==> Loosening FD and DVARS thresholds to preserve data."
    if [ ! -d ${QUICKQC_DIR}/qc_lv2 ]; then
        mkdir -p ${QUICKQC_DIR}/qc_lv2
    fi
    echo "No bold file left after QuickQC preprocessing. Resetting FD and DVARS thresholds to loose the thresholding."
    # check if the original thresholds are already very loose, if so, make them even looser
    if (( $(echo "$FD_th >= 0.5" | bc -l) )); then
        FD_th=2
    else
        FD_th=0.5
    fi
    if (( $(echo "$DV_th >= 75" | bc -l) )); then
        DV_th=100
    else
        DV_th=75
    fi
    echo "New FD threshold: $FD_th"
    echo "New DVARS threshold: $DV_th"

    cd $QUICKQC_DIR/bold;
    for bldrun in 0*; do
        #bldrun=$(echo $line | awk '{print $1}')
        DVARS_file="${QUICKQC_DIR}/bold/mc/${subname}_bld${bldrun}_*_motion_outliers_DVARS"
        FD_file="${QUICKQC_DIR}/bold/mc/${subname}_bld${bldrun}_*_motion_outliers_FDRMS"
        discard_seg=5
        lv2_output=${QUICKQC_DIR}/qc_lv2/${subname}_bld${bldrun}
        # obtain DVARS and FD files
        echo "DVARS file pattern: $DVARS_file"
        echo "FD file pattern: $FD_file"
        dvars_file=$(ls $DVARS_file)
        fd_file=$(ls $FD_file)
        echo "Using DVARS file: $dvars_file"
        echo "Using FD file: $fd_file"
        echo "=====> Running motion outliers level 2 for bold run $bldrun"
        lv2_cmd="$CBIG_MATLAB_RUNTIME_UTIL/CBIG_preproc_motion_outliers $dvars_file $fd_file $FD_th $DV_th $discard_seg $lv2_output"
        echo $lv2_cmd
        eval $lv2_cmd
    done

    # check level 2 motion outliers is more than 50% of the total volumes, if so, print a warning
    # lv2_output is a binary file, 1 indicates the volume is kept, 0 indicates the volume is discarded
    # compute the percentage of volumes kept
    num_runs_kept=0
    cd $QUICKQC_DIR/bold;
    for bldrun in 0*; do
        #bldrun=$(echo $line | awk '{print $1}')
        lv2_output=${QUICKQC_DIR}/qc_lv2/${subname}_bld${bldrun}_FDRMS${FD_th}_DVARS${DV_th}_motion_outliers.txt
        total_vols=$(wc -l < $lv2_output)
        kept_vols=$(grep -c "1" $lv2_output)
        perc_kept=$(echo "scale=2; $kept_vols / $total_vols * 100" | bc)
        # <=50
        if (( $(echo "$perc_kept <= 50" | bc -l) )); then
            echo "Warning: More than 50% of volumes are discarded for bold run $bldrun ($perc_kept% kept)"
        else
            echo "Current bold run $bldrun has $perc_kept% volumes kept after QuickQC preprocessing."
            num_runs_kept=$((num_runs_kept + 1))
        fi
    done

    if [ $num_runs_kept -eq 0 ]; then
        echo "!!!!!!!!!!!!!!!!!! Warning !!!!!!!!!!!!!!!!!!"
        echo "Warning: No bold runs have more than 50% of volumes kept after QuickQC preprocessing. Set threshold to be maximum."
        echo "NO motion censoring to preserve data. If possible, consider rescanning the subject."
        FD_th=10
        DV_th=200
    fi
    # check if bold folder exist or not if so, remove the quickQC bold folder to save space
    if [ -d $QUICKQC_DIR/bold ]; then
        rm -rf $QUICKQC_DIR/bold
    fi
    
else
    echo "==> QuickQC preprocessing successful for subject ${subname}, no need to adjust FD and DVARS thresholds."
fi

echo "-----------------------------------------"

# check if PREPROC_REST_DIR exists, if not, create it
if [ ! -d $PREPROC_REST_DIR ]; then
    mkdir -p $PREPROC_REST_DIR
fi

# update the original config file with new FD and DVARS thresholds
UPDATED_CONFIG_FILE=${PREPROC_REST_DIR}/config_${subname}.txt
if [ -f $UPDATED_CONFIG_FILE ]; then
    rm $UPDATED_CONFIG_FILE
fi
awk -v fd="$FD_th" -v dv="$DV_th" '{
  if ($0 ~ /CBIG_preproc_fslmcflirt_outliers/) {
    for (i=1; i<=NF; i++) {
      if ($i=="-FD_th") {
        $(i+1)=fd;
      }
      if ($i=="-DV_th") {
        $(i+1)=dv;
      }
    }
  }
  print
}' $CONFIG_FILE > $UPDATED_CONFIG_FILE
# export FD_th and DV_th to two separate files for future reference
echo $FD_th > ${PREPROC_REST_DIR}/FD_threshold.txt
echo $DV_th > ${PREPROC_REST_DIR}/DVARS_threshold.txt

# preprocess resting state data
preproc_cmd=$CBIG_CODE_DIR/stable_projects/preprocessing/CBIG_fMRI_Preproc2016/CBIG_preproc_fMRI_preprocess.csh
source activate CBIG_py3
csh $preproc_cmd -s ${subname} -output_d $(dirname $PREPROC_REST_DIR) -anat_s ${subname} -anat_d ${ANAT_DIR} -fmrinii $FMRINII_DIR/fmrinii_${subname}.txt -config ${UPDATED_CONFIG_FILE} \
-matlab_runtime_util $CBIG_MATLAB_RUNTIME_UTIL
source deactivate
