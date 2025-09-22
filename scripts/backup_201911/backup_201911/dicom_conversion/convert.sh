#!/usr/bin/env bash

set -e

BASE_DIR=" /media/rt/R61_storage/R61rtsz"

# User inputs.
dicom_directory="$1"
session="$2"
args=($@)
subjects=(${args[@]:2})

usage="usage: $(basename $0) dicom_directory session subject1 [subject2]..."

# Check for the required arguments.
if [ -z "$dicom_directory" ]; then
  echo "$(tput setaf 1)ERROR: base directory must be provided.$(tput sgr0)"
  echo "$usage"
  exit 1
fi
if [ -z "$session" ]; then
  echo "$(tput setaf 1)ERROR: session name must be provided.$(tput sgr0)"
  echo "$usage"
  exit 1
fi
if [ ${#subjects[@]} -eq 0 ]; then
  echo "$(tput setaf 1)ERROR: at least one subject must be provided.$(tput sgr0)"
  echo "$usage"
  exit 1
fi

set -u

# Path to singularity image with heudiconv.
singularity_image_path="${BASE_DIR}/singularity-images/heudiconv_0.5.4.sif"
# Path to data in BIDS format.
bids_directory="${BASE_DIR}/data"
# Path to scripts.
scripts_directory="${BASE_DIR}/scripts"

# When submitting a slurm job array, each job has its own ID, which will be in
# the range [0, n_subjects - 1]. We use this value to get the subject.
this_subject=${subjects} #[${SLURM_ARRAY_TASK_ID}]}

cmd="singularity run
  --bind "$(readlink -f $dicom_directory)":/dicoms:ro
  --bind "$(readlink -f $scripts_directory)":/scripts:ro
  --bind "$(readlink -f $bids_directory)":/data
  "$singularity_image_path"
    --dicom_dir_template='/dicoms/{subject}/{session}/*.dcm'
    --outdir=/data
    --heuristic='/scripts/dicom_conversion/heuristic_prisma.py/'
    --converter=dcm2niix
    --ses="$session"
    --subjects "$this_subject"
    --bids
    --minmeta"
#switch dicoms from trio or prisma
#--heuristic='/scripts/dicom_conversion/heuristic_prisma_T1w_selfother_motor.py/'
#--heuristic='/scripts/dicom_conversion/heuristic_prisma.py/'
#--heuristic='/scripts/dicom_conversion/heuristic_trio.py/'
#--heuristic=reproin

echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "+ LIST OF SUBJECTS: ${subjects[*]}"  # this funky syntax prints a bash array
echo "+ SUBMITTING SUBJECT $this_subject"
printf "+ CONVERSION COMMAND IS:\n\n"
printf "${cmd}\n\n"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

#for openmind usage
#module add openmind/singularity/3.0

# Run the conversion.
echo $cmd

echo "++++ FINISHED ++++"
