#!/bin/bash

subject=$1
session=$2

mkdir -p /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject:4:11}/masks

/cm/shared/openmind/fsl/5.0.9/bin/fslmaths /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.gfeat/cope1.feat/thresh_zstat1.nii.gz -thrP 99 /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.gfeat/cope1.feat/thresh_zstat1_thr_99.nii.gz

/cm/shared/openmind/fsl/5.0.9/bin/fslmaths /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.gfeat/cope1.feat/thresh_zstat1.nii.gz -thrP 95 /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.gfeat/cope1.feat/thresh_zstat1_thr_95.nii.gz



/cm/shared/openmind/fsl/5.0.9/bin/flirt -in /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.gfeat/cope1.feat/thresh_zstat1_thr_99.nii.gz -applyxfm -init /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.feat/reg/standard2example_func.mat -out /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject:4:11}/masks/stg_use -paddingsize 0.0 -interp trilinear -ref /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.feat/reg/example_func.nii.gz


/cm/shared/openmind/fsl/5.0.9/bin/flirt -in /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.gfeat/cope1.feat/thresh_zstat1.nii.gz -applyxfm -init /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.feat/reg/standard2example_func.mat -out /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject:4:11}/masks/stg_uthresh -paddingsize 0.0 -interp trilinear -ref /net/oms.ib.cluster/om4/group/gablab/data/R61rtsz/${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.feat/reg/example_func.nii.gz

