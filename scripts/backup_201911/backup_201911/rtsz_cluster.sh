#!/bin/bash


#Step 1: create cluster
#Step 2: create masks
#Step 3: create masks
#Step 4: run murfi for realtime

subj=$1
step=$2
thresh=$3
cluster1=$3
cluster2=$5
numclus=$6
subj_dir=/home/rt/rtsz/subjects/$subj

if [ ${step} = find_cluster ]
then
    echo "find cluster"
    cluster --in=$subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.gfeat/cope1.feat/stats/zstat1.nii.gz --thresh=$thresh -o $subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.gfeat/cope1.feat/stats/zstat1_cluster
    fsleyes /usr/local/fsl/data/standard/MNI152_T1_2mm_brain.nii.gz $subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.gfeat/cope1.feat/stats/zstat1_cluster.nii.gz -cm red  
fi

if [ ${step} = gen_stg_mask ]
then
    echo "creating masks"
    	fslmaths -dt float $subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.gfeat/cope1.feat/stats/zstat1_cluster.nii.gz -thr $cluster1 -uthr $cluster1 -bin /$subj_dir/mask/stg_mni
    	fsleyes /usr/local/fsl/data/standard/MNI152_T1_2mm_brain.nii.gz /$subj_dir/mask/stg_mni.nii.gz -cm green
  
fi


if [ ${step} = stg2subject ]
then
    echo "register stg to  subject space"
	flirt -in $subj_dir/mask/stg_mni.nii.gz -applyxfm -init $subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.feat/reg/standard2example_func.mat -out $subj_dir/mask/stg_use.nii.gz -paddingsize 0.0 -interp trilinear -ref $subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.feat/example_func.nii.gz

fsleyes $subj_dir/func/${subj}_ses-localizer_task-selfother_run-01_bold.feat/example_func.nii.gz /$subj_dir/mask/stg_use.nii.gz -cm green 

fi
