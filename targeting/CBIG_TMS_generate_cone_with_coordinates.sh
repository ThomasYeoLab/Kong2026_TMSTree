refnii=$1
loosebrainmask=$2
gmmask=$3
coord=$4
outnii=$5
#subname="MAPL001"
#set="1"
#coord="-36.9 62.9 43.6"
#outnii="/home/rkong/storage/ruby/data/TMS/Results/Cash/MAPL/neg_corr_cone/1sess/$subname/${subname}_set1_th0.1"
outdir=$(dirname "$outnii")
if [ ! -d $outdir ]; then
    mkdir -p $outdir
fi
#refnii="/mnt/nas/CSC7/Yeolab/Data/MAPL/PREPROC_REST_LONG/${subname}/${subname}_V01/vol/norm.nii.gz"
#loosebrainmask="/mnt/nas/CSC7/Yeolab/Data/MAPL/REST_LONG_loosemask/${subname}/${subname}_V01.long.${subname}_V01_V02_V09_V10_TEMP/loosebrainmask.bin.nii.gz"
#gmmask="/mnt/nas/CSC7/Yeolab/Data/MAPL/REST_LONG_loosemask/${subname}/${subname}_V01.long.${subname}_V01_V02_V09_V10_TEMP/gm_mask.bin.nii.gz"

for radii in {2,4,7,9,12}; do
    $B1N_CODE_DIR/targeting/plot_nifti $coord -rad $radii -val 1 -ref $refnii -o ${outnii}_rad${radii}_tmp.nii.gz
done

fslmaths ${outnii}_rad2_tmp.nii.gz -add ${outnii}_rad4_tmp.nii.gz \
-add ${outnii}_rad7_tmp.nii.gz \
-add ${outnii}_rad9_tmp.nii.gz \
-add ${outnii}_rad12_tmp.nii.gz ${outnii}_tmp.nii.gz

fslmaths ${outnii}_tmp.nii.gz -mas $loosebrainmask ${outnii}_loosebrain.nii.gz
fslmaths ${outnii}_tmp.nii.gz -mas $gmmask ${outnii}_gm.nii.gz

rm ${outnii}*_tmp.nii.gz