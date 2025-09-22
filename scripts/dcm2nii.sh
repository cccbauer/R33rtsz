#!/bin/bash

set -e

# for data on external hard drive
DICOM_DIR="/media/rt/R61_storage/R61rtsz/dicoms/"

# if data got downloaded to local disk (adjust as needed)
#DICOM_DIR="/home/rt/"

# User inputs.
subject="$1"
session="$2"
copy_dcm="$3"
args=($@)


# help
if [ ${subject} = help ]
then

  echo "$(tput setaf 1)USAGE: $(basename $0) <subject ID> <session_name> (e.g. 'real')"
  #echo "$(tput setaf 1)To COPY DICOMS: add copy as last argument.$(tput sgr0)"
  exit 1
fi

#unzip files

if [ -f ${DICOM_DIR}${subject}_ses-${session}.zip ];then
clear
	# CCCB version (all on the external HD?)
	#mkdir -p ${DICOM_DIR}${subject}_ses-${session}/dicom/dicom/
	echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
	echo "+ FOUND: ${DICOM_DIR}${subject}_ses-${session}.zip"
	echo "+ UNZIPPNG FILE"
        #unzip -q ${DICOM_DIR}${subject}_ses-${session}.zip -d ${DICOM_DIR}${subject}_ses-${session}/dicom
	#mv ${DICOM_DIR}${subject}_ses-${session}/dicom/*/*/*/*/* ${DICOM_DIR}${subject}_ses-${session}/dicom/dicom/
	#mv ${DICOM_DIR}${subject}_ses-${session}.zip ${DICOM_DIR}originalzipped
	
	# JZ version (unzip to local drive)
	mkdir -p /home/rt/rtsz/temp_dicoms/${subject}/ses-${session}/dicom
	unzip -q ${DICOM_DIR}${subject}_ses-${session}.zip -d /home/rt/rtsz/temp_dicoms/${subject}/ses-${session}/dicom
#own folder from openmind
	mv /home/rt/rtsz/temp_dicoms/${subject}/*/*/*/*/* /home/rt/rtsz/temp_dicoms/${subject}/ses-${session}/dicom/
#dicoms from NU Prisma
#mv /home/rt/rtsz/temp_dicoms/${subject}/ses-${session}/dicom/*/*/*/*/IM-* /home/rt/rtsz/temp_dicoms/${subject}/ses-${session}/dicom/
fi


cmd="singularity run /home/rt/singularity-images/heudiconv_0.5.4.sif 
  -d /home/rt/rtsz/temp_dicoms/{subject}/ses-{session}/*/*.dcm 
  -o /home/rt/rtsz/rawdata/
  -f /home/rt/rtsz/scripts/dicom_conversion/heuristic_R61NEU.py 
  -c dcm2niix
  -b
  -s ${subject} 
  -ss ${session} 
  --overwrite"

#-f /home/rt/rtsz/scripts/dicom_conversion/heuristic.py
#-f reproin 

echo "+ CNONVERTING dcm2nii for SUBJECT ${subject}"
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
mkdir -p /home/rt/rtsz/data/sub-${subject}/ses-${session}/fsfs
#rm -r /home/rt/rtsz/temp_dicoms/${subject}/

# RUN THIS LINE IF HEUDICONV HAS FAILED ONE TIME TO CLEAR THE ERROR LOG
#rm -r /home/rt/rtsz/data/.heudiconv/
echo "++++ FINISHED ++++"

#this is the singularity command if you want to run it by itself
#singularity run /home/rt/singularity-images/heudiconv_0.5.4.sif -d /home/rt/rtsz/dicoms/{subject}/ses-{session}/*/*.dcm -o /home/rt/rtsz/data/ -f /home/rt/rtsz/scripts/dicom_conversion/heuristic.py -s R61rtsz537 -ss real --overwrite


