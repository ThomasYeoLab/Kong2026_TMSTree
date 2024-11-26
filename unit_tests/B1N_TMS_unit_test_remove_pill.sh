#!/bin/sh

while getopts "r:o:" opt; do
    case $opt in
        r) RECON_ALL_DIR="$OPTARG"
        ;;
        o) OUTPUT_DIR="$OPTARG"
        ;;
        \?) echo "Usage: cmd [-r] [-o]"
        ;;
    esac
done

sess=$(basename "${RECON_ALL_DIR}")
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

if [ ! -d "${OUTPUT_DIR}/temp" ]; then
    mkdir -p "${OUTPUT_DIR}/temp"
fi
if [ ! -d "${OUTPUT_DIR}/bet" ]; then
    mkdir -p "${OUTPUT_DIR}/bet"
fi

log_file="${OUTPUT_DIR}/${sess}_remove_pill.log"
if [ -e "${log_file}" ]; then
    rm ${log_file}
fi

orig="${OUTPUT_DIR}/temp/orig.nii"
orig_ad="${OUTPUT_DIR}/temp/orig_ad.nii.gz"
mri_convert ${RECON_ALL_DIR}/mri/orig.mgz ${orig}

pill_x=169
pill_y=43
pill_z=158
pill_xyz="${pill_x} ${pill_y} ${pill_z}"

cmd="fslmaths ${orig} -mul 0 -add 1 -roi $((pill_x - 1)) 2 $((pill_y - 1)) 2 $((pill_z - 1)) 2 0 1 ${orig_ad}"
echo $cmd >> ${log_file}
eval $cmd
fslmaths ${orig_ad} -s 3 ${orig_ad}
fslmaths ${orig_ad} -thr 0.005 -bin ${orig_ad}
fslmaths ${orig_ad} -mul -1 -add 1 ${orig_ad}
fslmaths ${orig} -mul ${orig_ad} ${orig_ad} -odt int

bet_thre=0.5
orig_bet=${orig_ad}
ad_flag="YES"

cmd="bet ${orig_bet} ${OUTPUT_DIR}/bet/orig_bet -A -f ${bet_thre} -g 0"
echo $cmd >> ${log_file}
eval $cmd

orig_sm="${OUTPUT_DIR}/temp/orig_sm.nii.gz"
orig_rm="${OUTPUT_DIR}/temp/orig_rm.nii.gz"

mask="${OUTPUT_DIR}/bet/orig_bet_outskin_mask.nii.gz"
mask_e1="${OUTPUT_DIR}/bet/orig_bet_outskin_mask_e1.nii.gz"
mri_binarize --i ${mask} --erode 1 --o ${mask_e1} --min 1
pill_bin="${OUTPUT_DIR}/temp/pill_bin.nii.gz"
pill_sm="${OUTPUT_DIR}/temp/pill_sm.nii.gz"
fslmaths ${orig} -thr 100 -bin ${pill_bin}
fslmaths ${pill_bin} -sub ${mask_e1} ${pill_bin}
fslmaths ${pill_bin} -bin ${pill_bin}
fslmaths ${pill_bin} -s 1 ${pill_bin}
fslmaths ${pill_bin} -thr 0.3 -bin ${pill_bin}
fslmaths ${pill_bin} -s 0.5 ${pill_sm}
fslmaths ${orig} -mul ${pill_sm} ${orig_rm}
fslmaths -dt int ${orig} -sub ${orig_rm} ${orig_rm}
fslmaths ${orig_rm} -s 1 ${orig_sm}
new_mask="${OUTPUT_DIR}/temp/mask.nii.gz"
fslmaths ${orig_sm} -thr 30 -bin ${new_mask}
fslmaths ${new_mask} -add ${mask} -bin ${new_mask}
fslmaths ${new_mask} -s 1 ${new_mask}
fslmaths ${new_mask} -thr 0.5 -bin ${new_mask}
fslmaths ${new_mask} -s 1 ${new_mask}
