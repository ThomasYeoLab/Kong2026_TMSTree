# B1N preprocessing scripts

This directory contains additional scripts for preprocessing the B1N data. This assumes both T1 and functional images have been processed already. The additional preprocessing steps are as follows:

## Projecting preprocessed data from native functional space to native T1 space

+ B1N_preproc_func2T1.sh
    + This script projects the preprocessed resting state data from native functional space to native T1 space. This is a general script. Note that this script only works if data was processed using the CBIG preprocessing pipeline.

## BET skull mesh extraction

+ B1N_preproc_BETsurf.sh
    + This script extracts the skull mesh from the T1 data using the BET toolbox. This is a general script.
