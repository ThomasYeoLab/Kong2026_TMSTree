# B1N preprocessing scripts

This directory contains additional scripts for preprocessing the B1N data. This assumes both T1 and functional images have been processed already. The additional preprocessing steps are as follows:

## Projecting preprocessed data from native functional space to native T1 space

+ B1N_preproc_func2T1.sh
    + This script projects the preprocessed resting state data from native functional space to native T1 space. This is a general script. Note that this script only works if data was processed using the CBIG preprocessing pipeline.


```
PREPROC_REST_DIR=/path/to/preprocessed/resting/state/data  # path to preprocessed resting state data directory
RECON_ALL_DIR=/path/to/recon/all/directory  # path to FreeSurfer recon-all directory
MASK_DIR=/path/to/brain/mask/directory  # output directory where the masks will be stored
sm=4  # smoothing parameter
reduce_mem_flag=1  # flag to reduce memory usage, we recommend setting this to 1
nrun=001 # run number, if you have multiple runs, you can loop through this
FD=0.2  # framewise displacement threshold
DVARS=50  # DVARS threshold
B1N_preproc_func2T1.sh -p $PREPROC_REST_DIR -r $RECON_ALL_DIR -m $MASK_DIR -u $nrun -h $sm $reduce_mem_flag -f $FD -d $DVARS"
```

## BET skull mesh extraction

+ B1N_preproc_BETsurf.sh
    + This script extracts the skull mesh from the T1 data using the BET toolbox. This is a general script.

```
RECON_ALL_DIR=/path/to/recon/all/directory  # path to FreeSurfer recon-all directory
BETsurf_DIR=/path/to/output/BET/surf/directory  # output directory where the BET skull mesh will be stored
BETparam=0.5  # BET parameter, you can adjust this value based on the quality of the skull mesh, default is 0.5. If the scalp surface is too tight, decrease this value. If the scalp surface is too loose, increase this value.
B1N_preproc_BETsurf.sh -r $RECON_ALL_DIR -b $BETsurf_DIR -a $BETparam"
```
