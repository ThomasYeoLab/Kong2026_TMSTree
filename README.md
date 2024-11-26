# 2024_B1N_scripts

This repo contains scripts for the B1N project. The repo is organized into the following directories:

## [preprocessing](preprocessing/README.md)

This directory contains scripts for preprocessing the B1N data.

The scripts inside the `preprocessing` directory are specific to the B1N dataset, therefore, they are prefixed with `B1N_preproc_`. There is a single wrapper script, `B1N_preproc_allin1.sh`, that runs all the preprocessing steps for a given subject and timepoint. This script is submitted to the cluster using the `submit_B1N_preproc_allin1.sh` script.

Check the [preprocessing README](preprocessing/README.md) for more details.


## [remove_pill](remove_pill/README.md)

This directory contains scripts for removing the Vitamin Epill for T1 image from the B1N data. This step is needed because 1) nurse shouldn't know the location of BeamF3, 2) the pill can cause artifacts in the T1 image, extracting skull mesh will be problematic. Removing E-pill is a interactive process, and the scripts in this directory are used to facilitate the process. User needs to manually check the result and decide whether to tune the parameters or not.

Check the [remove_pill README](remove_pill/README.md) for more details.

## [targeting](targeting/README.md)

This directory contains scripts for targeting the B1N participants.

The scripts inside the `targeting` directory are specific to the B1N dataset. There are two sets of prefixes: `B1N_tms_` and `CBIG_TMS_`. The `B1N_tms_` scripts are specific to the B1N dataset, while the `CBIG_TMS_` scripts are general and can be used for any dataset. `B1N_tms_` scripts are wrappers for the `CBIG_TMS_` scripts. `B1N_tms_target_wrapper.m` is the main wrapper script for the targeting pipeline. It takes the subject ID and a timepoint as arguments and runs the targeting pipeline for that subject on that timepoint. `submit_B1N_tms_target_wrapper.sh` is a wrapper to submit the `B1N_tms_target_wrapper.m` script to the cluster.

Check the [targeting README](targeting/README.md) for more details.