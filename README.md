# TMS scripts (**PRIVATE**)

This repository contains internal research and development code maintained by the laboratory team. It is intended for algorithm prototyping, method exploration, and experimental development.

## Key Notes:

This repository is not production-ready and is not intended for commercial use.

Selected stable components may eventually be integrated into a commercial product or prepared for publication releases following internal review and approval.

Code here may be incomplete, experimental, or unstable.

Access is restricted to authorized personnel only.

License:
All code in this repository is governed by the Internal Research Use License: usage is restricted to research and development purposes, and redistribution or commercial use is prohibited. For more details, please refer to the LICENSE file in the root directory.

The repo is organized into the following directories:

## [preprocessing](preprocessing/README.md)

This directory contains scripts for preprocessing the B1N data.

The scripts inside the `preprocessing` directory are specific to the B1N dataset, therefore, they are prefixed with `B1N_preproc_`. There is a single wrapper script, `B1N_preproc_allin1.sh`, that runs all the preprocessing steps for a given subject and timepoint. This script is submitted to the cluster using the `submit_B1N_preproc_allin1.sh` script.

Check the [preprocessing README](preprocessing/README.md) for more details.


## [targeting](targeting/README.md)

This directory contains scripts for targeting the B1N participants.

To directly use the wrapper scripts `submit_B1N_tms_target_wrapper.sh` or `B1N_tms_target_wrapper.sh`, user needs to first compile the following MATLAB scripts into standalone applications using MATLAB Compiler:
- B1N_tms_parcellation.m
- B1N_tms_generate_FC.m
- B1N_tms_FC_target.m
- B1N_tms_target_report_pdf.m

The scripts inside the `targeting` directory are specific to the B1N dataset. There are two sets of prefixes: `B1N_tms_` and `CBIG_TMS_`. The `B1N_tms_` scripts are specific to the B1N dataset, while the `CBIG_TMS_` scripts are general and can be used for any dataset. `B1N_tms_` scripts are wrappers for the `CBIG_TMS_` scripts. `B1N_tms_target_wrapper.m` is the main wrapper script for the targeting pipeline. It takes the subject ID and a timepoint as arguments and runs the targeting pipeline for that subject on that timepoint. `submit_B1N_tms_target_wrapper.sh` is a wrapper to submit the `B1N_tms_target_wrapper.sh` script to the cluster.

Check the [targeting README](targeting/README.md) for more details.