#!/bin/bash

##Input taken: subject_ID, Step#, roi, run##

#Step 1: disable wireless internet, set MURFI_SUBJECTS_DIR, and NAMEcd
#Step 2: receive 2 volume scan
#Step 3: create masks
#Step 4: run murfi for realtime

subj=$1
step=$2
run=$3
subj_dir=/home/rt/rtsz/subjects/$subj

if [ ${step} = 1 ]
then
    export MURFI_SUBJECTS_DIR=/home/rt/rtsz/subjects/
    export MURFI_SUBJECT_NAME=$subj
    echo "$MURFI_SUBJECT_NAME"
    echo "$MURFI_SUBJECTS_DIR"
    echo "disabling wireless internet"
    ifdown wlan0
    echo "checking the presence of scanner and stim computer"
    ping 192.168.2.1
    ping 192.168.2.6
fi 
  
if [ ${step} = 2 ]
then
    echo "ready to receive 2 volume scan"
    murfi -f $subj_dir/xml/rtsz_2vol.xml
fi


if [ ${step} = 3 ]
then
    echo "registering stg mask"
    echo python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/stg_use.nii.gz -m $subj_dir/xfm/study_ref.nii
    mv $subj_dir/mask/stg_use.nii.gz $subj_dir/mask/stg.nii.gz 
    echo "registering non mask"
    #python /home/rt/register2mean.py -s $subj_dir -r /home/rt/rtsz/subjects/390_rtsz/mask/non_use.nii -m $subj_dir/xfm/study_ref.nii
    python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/non_use.nii.gz -m $subj_dir/xfm/study_ref.nii
    mv $subj_dir/mask/non_use.nii.gz $subj_dir/mask/non.nii.gz
    gunzip $subj_dir/mask/*
    fsleyes $subj_dir/xfm/study_ref.nii $subj_dir/mask/stg.nii -cm red $subj_dir/mask/non.nii -cm green
fi

if [ ${step} = 4 ]
then
    murfi -f $subj_dir/xml/$subj'_run'$run.xml
fi
