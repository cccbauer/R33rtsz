#! /bin/bash

##Input taken: subject_ID, Step#, roi, run##

#Step 1: disable wireless internet, set MURFI_SUBJECTS_DIR, and NAMEcd
#Step 2: receive 2 volume scan
#Step 3: create masks
#Step 4: run murfi for realtime

subj=$1
step=$2
run=$3
subj_dir=/home/rt/rtsz/subjects/$subj

if [ ${step} = setup ]
then
    export MURFI_SUBJECTS_DIR=/home/rt/rtsz/subjects/
    export MURFI_SUBJECT_NAME=$subj
    echo "$MURFI_SUBJECT_NAME"
    echo "$MURFI_SUBJECTS_DIR"
    #echo "disabling wireless internet"
    #ifdown wlan0
    echo "checking the presence of scanner and stim computer"
    ping 192.168.2.1
    ping 192.168.2.6
fi 
  
if [ ${step} = 2vol ]
then
    echo "ready to receive 2 volume scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_2vol.xml
fi

cp $subj_dir/mask/mni/* $subj_dir/mask/ 

 #this step is no longer needed since we are processing everything in subjectspace, see localizer.sh
if [ ${step} = register ]
then
    echo "registering stg mask"
    python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/mni/stg_mni.nii -m $subj_dir/xfm/study_ref.nii
    mv $subj_dir/mask/stg_mni.nii $subj_dir/mask/stg.nii 
    echo "registering smc mask"
    python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/mni/smc_mni.nii -m $subj_dir/xfm/study_ref.nii
    mv $subj_dir/mask/smc_mni.nii $subj_dir/mask/smc.nii 
    echo "registering dmn mask"
    python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/mni/dmn_mni.nii -m $subj_dir/xfm/study_ref.nii
    echo "registering cen mask"
    python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/mni/cen_mni.nii -m $subj_dir/xfm/study_ref.nii
    mv $subj_dir/mask/cen_mni.nii $subj_dir/mask/cen.nii 
    echo "registering non mask"
    python /home/rt/rtsz/scripts/register2mean.py -s $subj_dir -r $subj_dir/mask/non_mni.nii -m $subj_dir/xfm/study_ref.nii
    mv $subj_dir/mask/non_mni.nii $subj_dir/mask/non.nii
    gunzip $subj_dir/mask/*
    fsleyes $subj_dir/xfm/study_ref.nii $subj_dir/mask/stg.nii -cm red $subj_dir/mask/non.nii -cm green
fi

if [ ${step} = stg_feedback ]
then
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/$subj'_run'$run.xml
fi

if  [ ${step} = rtdmn_feedback ]
then
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_rtdmn.xml
fi
