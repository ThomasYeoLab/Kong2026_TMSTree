#/bin/bash

B1N_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N
B1N_CODE_DIR=${B1N_DIR}/2024_B1N_scripts
subname=B1N000
t=t0

if [ ! -d ${B1N_DIR}/Preproc/RECON_ALL/${subname} ]; then
    mkdir -p ${B1N_DIR}/Preproc/RECON_ALL/${subname}
fi
if [ ! -d ${B1N_DIR}/Preproc/BETsurf/${subname} ]; then
    mkdir -p ${B1N_DIR}/Preproc/BETsurf/${subname}
fi
ln -s ${B1N_DIR}/Preproc/RECON_ALL/B1N001/B1N001_t0 ${B1N_DIR}/Preproc/RECON_ALL/${subname}/${subname}_${t}
ln -s ${B1N_DIR}/Preproc/BETsurf/B1N001/B1N001_t0 ${B1N_DIR}/Preproc/BETsurf/${subname}/${subname}_${t}

for folder in "${B1N_DIR}/Preproc/PREPROC_REST/B1N001/B1N001_t0"/*; do
    folder_name=$(basename "$folder")
    if [ "$folder_name" == "bold" ]; then
        continue
    fi
    if [ ! -d ${B1N_DIR}/Preproc/PREPROC_REST/${subname}/${subname}_${t}/${folder_name} ]; then
        mkdir -p ${B1N_DIR}/Preproc/PREPROC_REST/${subname}/${subname}_${t}/${folder_name}
    fi
    for file in "$folder"/*; do
        filename=$(basename "$file")
        ln -s "$file" "${B1N_DIR}/Preproc/PREPROC_REST/${subname}/${subname}_${t}/${folder_name}/${filename/B1N001_t0/${subname}_${t}}"
    done
done
for folder in "${B1N_DIR}/Preproc/PREPROC_REST/B1N001/B1N001_t0/bold"/*; do
    folder_name=$(basename "$folder")
    if [ ! -d ${B1N_DIR}/Preproc/PREPROC_REST/${subname}/${subname}_${t}/bold/${folder_name} ]; then
        mkdir -p ${B1N_DIR}/Preproc/PREPROC_REST/${subname}/${subname}_${t}/bold/${folder_name}
    fi
    for file in "$folder"/*; do
        filename=$(basename "$file")
        ln -s "$file" "${B1N_DIR}/Preproc/PREPROC_REST/${subname}/${subname}_${t}/bold/${folder_name}/${filename/B1N001_t0/${subname}_${t}}"
    done
done

set_env_cmd="source ${B1N_CODE_DIR}/config/config.sh"

# LOG_DIR: the directory where the logs are stored
LOG_DIR=${B1N_DIR}/TMS_results/logs/${subname}/${subname}_${t}

if [ ! -d $LOG_DIR ]; then
    mkdir -p $LOG_DIR
fi

cmd="$set_env_cmd; cd ${B1N_CODE_DIR}/targeting;"
cmd="$cmd matlab -nosplash -nodisplay -nodesktop -r "
cmd="$cmd \"clear;clc;close all;B1N_tms_target_wrapper \
$subname $t; exit; \" "
cmd="$cmd | tee -a $LOG_DIR/tms_target"

temp_script_file="${LOG_DIR}/temp_script.sh"
echo '#!/bin/bash' > ${temp_script_file}
echo ${cmd} >> ${temp_script_file}
chmod 755 ${temp_script_file}

$CBIG_CODE_DIR/setup/CBIG_pbsubmit -cmd "${temp_script_file}" -walltime 10:00:00 -mem 80G -name "B1N_tar" -ncpus 4
