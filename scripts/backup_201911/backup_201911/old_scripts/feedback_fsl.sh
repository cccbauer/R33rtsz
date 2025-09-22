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
subject_data_dir=/home/rt/rtsz/data/sub-${subj}/ses-localizer/func/
if [ ${step} = setup ]
then
    export MURFI_SUBJECTS_DIR=/home/rt/rtsz/subjects/
    export MURFI_SUBJECT_NAME=$subj
    echo "$MURFI_SUBJECT_NAME"
    echo "$MURFI_SUBJECTS_DIR"
    #echo "disabling wireless internet"
    #ifdown wlan0
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "checking the presence of scanner and stim computer"
    ping 192.168.2.1
    ping 192.168.2.6
fi 
  
if [ ${step} = 2vol ]
then
    echo "ready to receive 2 volume scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_2vol.xml
fi


 #this step is no longer needed since we are processing everything in subjectspace, see localizer.sh
if [ ${step} = register ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    for mni_mask in {stg,dmn,cen,smc};do
    echo "+ REGISTERING ${mni_mask} TO study_ref" 
    bet $subj_dir/xfm/study_ref $subj_dir/xfm/study_ref_brain  -f 0.5 -g 0
    flirt -in mean_brain.nii.gz -ref $subj_dir/xfm/study_ref_brain.nii.gz -out $subj_dir/xfm/mean2study -omat $subj_dir/xfm/mean2study.mat -dof 12
    flirt -in $subj_dir/mask/mni/${mni_mask}_mni.nii.gz -ref $subj_dir/xfm/study_ref_brain.nii.gz -init $subj_dir/xfm/mean2study.mat -applyxfm -dof 12 -datatype short -out $subj_dir/mask/${mni_mask} 
     
    gunzip $subj_dir/mask/${mni_mask}.nii.gz
    done
    cp $subj_dir/mask/dmn.nii $subj_dir/mask/non.nii
    echo "+ INSPECT"
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    mango $subj_dir/xfm/study_ref.nii -o $subj_dir/mask/stg.nii 
fi

if [ ${step} = stg ]
then
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/$subj'_run'$run.xml
fi

if  [ ${step} = rtdmn ]
then
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_rtdmn.xml
fi

if  [ ${step} = smc ]
then
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/$subj'_run'$run.xml
fi
