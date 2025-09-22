#!/bin/bash

set -e

DICOM_DIR=" /media/rt/R61_storage/R61rtsz/dicoms/"

# User inputs.
subject="$1"
session="$2"
copy_dcms="$3"
args=($@)

usage="usage: $(basename $0) subject session copy[optional]"

# Check for the required arguments.
if [ -z "$subject" ]; then
  echo "$(tput setaf 1)ERROR: subject ID must be provided.$(tput sgr0)"
  echo "$usage"
  exit 1
fi
if [ -z "$session" ]; then
  echo "$(tput setaf 1)ERROR: session name must be provided (e.g. 'real').$(tput sgr0)"
  echo "$usage"
  exit 1
fi
if  [ -z "$copy_dcms" ]; then
  echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
  echo "$(tput setaf 1)To COPY DICOMS: add copy as last argument.$(tput sgr0)"
  echo "$usage"
  sleep 5
fi

#copy dicoms from external drive to right place 
#check if folder exist, else create one
if [ $copy_dcms == copy ]; then
  if ! [ -d "/home/rt/rtsz/temp_dicoms/$subject/ses-$session" ];then
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+ FOUND $DICOM_DIR${subject}_ses-$session/*/ "
    echo "+ COPYING DICOMS TO /home/rt/rtsz/temp_dicoms/$subject/ses-$session"
    mkdir /home/rt/rtsz/temp_dicoms/$subject/ses-$session
    cp -r $DICOM_DIR${subject}_ses-$session/*/* /home/rt/rtsz/temp_dicoms/$subject/ses-$session/
    else
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+ FOUND $DICOM_DIR${subject}_ses-$session/* "
    echo "+ COPYING DICOMS TO /home/rt/rtsz/temp_dicoms/$subject/ses-$session"
    cp -r $DICOM_DIR${subject}_ses-$session/*/* /home/rt/rtsz/temp_dicoms/$subject/ses-$session/
fi
fi
rm -r /home/rt/rtsz/data/.heudiconv/

cmd="singularity run /home/rt/singularity-images/heudiconv_0.5.4.sif 
  -d /home/rt/rtsz/temp_dicoms/{subject}/ses-{session}/*/*.dcm 
  -o /home/rt/rtsz/data/ 
  -f /home/rt/rtsz/scripts/dicom_conversion/heuristic.py 
  -s ${subject} 
  -ss ${session} 
  --overwrite"



echo "+ CNONVERTING dcm2nii for SUBJECT $subject"
printf "+ CONVERSION COMMAND IS:\n\n"
printf "${cmd}\n\n"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

#for openmind usage
#module add openmind/singularity/3.0

# Run the conversion.
$cmd

echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "+ dcm2nii CONVERSION SUCCESFULL"
echo "+ DELETING LOCAL DICOMS"
rm -r /home/rt/rtsz/temp_dicoms/$subject/
echo "++++ FINISHED ++++"

#this is the singularity command if you want to run it by itself
#singularity run /home/rt/singularity-images/heudiconv_0.5.4.sif -d /home/rt/rtsz/dicoms/{subject}/ses-{session}/*/*.dcm -o /home/rt/rtsz/data/ -f /home/rt/rtsz/scripts/dicom_conversion/heuristic.py -s R61rtsz537 -ss real --overwrite



