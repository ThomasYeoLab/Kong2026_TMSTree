# TMS scripts (**PRIVATE**)

This repository contains internal research and development code maintained by the laboratory team. It is intended for algorithm prototyping, method exploration, and experimental development.

## Key Notes:

This repository is not production-ready and is not intended for commercial use.

Selected stable components may eventually be integrated into a commercial product or prepared for publication releases following internal review and approval.

Code here may be incomplete, experimental, or unstable.

Access is restricted to authorized personnel only.

License:
All code in this repository is governed by the Internal Research Use License: usage is restricted to research and development purposes, and redistribution or commercial use is prohibited. For more details, please refer to the LICENSE file in the root directory.


**IMPORTANT NOTICE FOR RELEASING:**

```
Please do not release the raw code `CBIG_TMS_MSHBM_target_scalp` and `CBIG_TMS_M1_target_scalp` under `targeting`. Instead, you should compile the wrapper script calling these functions `B1N_tms_FC_target` and only release the complied version. Please note that it's possible you don't use the `B1N_tms_FC_target.m` script but have your own version which calls the `CBIG_TMS_MSHBM_target_scalp` code. In that case please also make sure you compile your own version before releasing the code. This is to protect the internal code. Thank you for your understanding! If you are not sure how to do this, please contact the Ruby Kong (roo.cone@gmail.com) for help. 
```

### Compiling the wrapper script
To compile the wrapper script `B1N_tms_FC_target.m`, you can use the following command in MATLAB:

```
mcc -m B1N_tms_FC_target.m
```

The repo is organized into the following directories:

## [preprocessing](preprocessing/README.md)

This directory contains additional preprocessing scripts for data. This assumes that the data has already been preprocessed using CBIG preprocessing pipeline.

Check the [preprocessing README](preprocessing/README.md) for more details.


## [targeting](targeting/README.md)

This directory contains scripts for B1N targeting scripts.

- B1N_tms_parcellation.m
- B1N_tms_generate_FC.m
- B1N_tms_FC_target.m

Check the [targeting README](targeting/README.md) for more details.