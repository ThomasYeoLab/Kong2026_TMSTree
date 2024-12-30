#! /bin/sh
#

# DO NOT CHANGE: This clears old freesurfer variables if they previously exists
if [ -n "$FREESURFER_HOME" ]; then
    # Save LD_LIBRARY_PATH to restore it later. This variable defines shared libraries used
    # by matlab to open GUI/compute/etc.
    # clear_fs_env.csh removes it when clearing old freesurfer variables but does not set it back again.
    LD_LIBRARY_PATH_CURRENT=$LD_LIBRARY_PATH

    # Clear old freesurfer variables
    while read cmd var; do
        if [[ $cmd == "unsetenv" ]]; then
            eval "unset $var"
        fi
    done < $FREESURFER_HOME/bin/clear_fs_env.csh

    # Restore old LD_LIBRARY_PATH
    export LD_LIBRARY_PATH=$LD_LIBRARY_PATH_CURRENT
    unset LD_LIBRARY_PATH_CURRENT
fi

# PLEASE CHANGE: Please specify location of CBIG repository
export CBIG_CODE_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/CBIG_repo/CBIG-0.33.0-An2024_DeepResBat

# PLEASE CHANGE: define locations for these libraries
export FREESURFER_HOME=/apps/freesurfer/5.3.0
export CBIG_MATLAB_DIR="" # leave empty to test if scripts can be run without MATLAB
export CBIG_SPM_DIR=/apps/spm/spm12
export CBIG_AFNI_DIR=/apps/afni/AFNI_2011_12_21_1014/linux_openmp_64
export CBIG_ANTS_DIR=/apps/ants/ants_v2.2.0/BUILD/bin/
export CBIG_WB_DIR=/apps/HCP/workbench-1.1.1/
export CBIG_FSLDIR=/apps/fsl/5.0.10
export CBIG_MRICRON_DIR=/apps/mricron/mricron_2May2016

## B1N specific variables
# B1N_CODE_DIR: the directory where the B1N scripts are stored
export B1N_CODE_DIR=/home/rkong/storage/ruby/data/B1N_scripts/2024_B1N_scripts
# B1N_LIB_DIR: the directory where the lib_data, CBIG_repo is stored
export B1N_LIB_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects
# B1N_OUT_DIR: the directory where the output files are stored
export B1N_OUT_DIR=/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_B1N


# DO NOT CHANGE: define scheduler location
export CBIG_SCHEDULER_DIR=/opt/pbs/bin

# DO NOT CHANGE: set up your environment with the configurations above
SETUP_PATH=$CBIG_CODE_DIR/setup/CBIG_generic_setup.sh
source $SETUP_PATH

# DO NOT CHANGE: set up temporary directory for MRIread from FS6.0 for CBIG 
# members using the HPC, Other users should comment this out
export TMPDIR=/tmp

# Do NOT CHANGE: set up MATLABPATH so that MATLAB can find startup.m in our repo 
export MATLABPATH=$CBIG_CODE_DIR/setup

# Do NOT CHANGE: set up MATLAB_RUNTIME_DIR to run compiled MATLAB scripts without MATLAB installed 
export MATLAB_RUNTIME_DIR=/apps/matlab/MATLAB_Compiler_Runtime/v95

export LD_LIBRARY_PATH=${MATLAB_RUNTIME_DIR}/runtime/glnxa64:\
${MATLAB_RUNTIME_DIR}/bin/glnxa64:${MATLAB_RUNTIME_DIR}/sys/os/glnxa64:\
${MATLAB_RUNTIME_DIR}/sys/opengl/lib/glnxa64:${LD_LIBRARY_PATH}
# specified the default Python environment.
# Please UNCOMMENT if you follow CBIG's set up for Python environments.
# We use Python version 3.5 as default.
# Please see $CBIG_CODE_DIR/setup/python_env_setup/README.md for more details.
# source activate CBIG_py3
