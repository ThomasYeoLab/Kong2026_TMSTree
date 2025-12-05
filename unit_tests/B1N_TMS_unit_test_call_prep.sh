#!/bin/bash

B1N_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N
B1N_CODE_DIR=${B1N_DIR}/2024_B1N_scripts

subname=B1N000
t=t1

if [ ! -d ${B1N_DIR}/Raw/DICOM/${subname} ]; then
    mkdir -p ${B1N_DIR}/Raw/DICOM/${subname}
fi
ln -s ${B1N_DIR}/Raw/DICOM/B1N001/B1N001_t0 ${B1N_DIR}/Raw/DICOM/${subname}/${subname}_${t}

if [ ! -d ${B1N_DIR}/Raw/NIFTI_remove_pill/${subname} ]; then
    mkdir -p ${B1N_DIR}/Raw/NIFTI_remove_pill/${subname}
fi
ln -s ${B1N_DIR}/Raw/NIFTI_remove_pill/B1N001/B1N001_t0 ${B1N_DIR}/Raw/NIFTI_remove_pill/${subname}/${subname}_${t}

LOG_DIR=${B1N_DIR}/Preproc/logs/${subname}/${subname}_${t}

if [ ! -d $LOG_DIR ]; then
  mkdir -p $LOG_DIR
fi

cmd="sh ${B1N_CODE_DIR}/preprocessing/B1N_preproc_allin1.sh"
cmd="$cmd -s ${subname} -t ${t}"

temp_script_file="${LOG_DIR}/temp_script.sh"
echo '#!/bin/bash' > ${temp_script_file}
echo ${cmd} >> ${temp_script_file}
chmod 755 ${temp_script_file}

$CBIG_CODE_DIR/setup/CBIG_pbsubmit -cmd "${temp_script_file}" -walltime 40:00:00 -mem 150G -ncpus 4 -name "B1N_prep" -joberr "${LOG_DIR}/preproc_allin1.err" -jobout "${LOG_DIR}/preproc_allin1.out"
