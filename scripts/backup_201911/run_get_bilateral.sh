#!/bin/bash

subject=$1
session=$2
threshold=$3
mkdir -p /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject:4:11}/masks

/cm/shared/openmind/fsl/5.0.9/bin/fslmaths /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-motor_run-01.feat/thresh_zstat3.nii.gz -thrP ${threshold} /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-motor_run-01.feat/thresh_zstat3_thr_${threshold}.nii.gz

cp /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-motor_run-01.feat/thresh_zstat3_thr_${threshold}.nii.gz /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject:4:11}/masks/bilateral_use.nii.gz

cp /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-motor_run-01.feat/thresh_zstat3.nii.gz /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject:4:11}/masks/bilateral_uthresh.nii.gz
