#!/bin/bash

##Input taken: subject_ID, Step#, roi, run##

#Step 1: export subjects_dir and subject_name
#Step 2: receive 2 volume scan
#Step 3: create masks
#Step 4: run murfi for realtime

subj=$1
step=$2
run=$3
self_other_script_1_version=$4
self_other_script_1_version_run=$5
self_other_script_2_version=$6
self_other_script_2_version_run=$7

subj_dir=/home/rt/rtsz/subjects/$subj

export MURFI_SUBJECT_NAME=$subj
if [ ${step} = setup ]
then
    export MURFI_SUBJECTS_DIR=/home/rt/rtsz/subjects/
    export MURFI_SUBJECT_NAME=$subj
    echo $MURFI_SUBJECT_NAME
    echo $MURFI_SUBJECTS_DIR
    #echo "disabling wireless internet"
    #ifdown wlan0
    echo "checking the presence of scanner and stim computer"
    ping 192.168.2.1
    #ping 192.168.2.6
fi 
  
if [ ${step} = 2vol ]
then
    echo "ready to receive 2 volume scan"
#singularity exec /home/rt/murfi2.sif
    singularity exec /home/rt/singularity-images/murfi2.sif  murfi -f $subj_dir/xml/rtsz_2vol.xml
fi

if [ ${step} = rest ]
then
    echo "ready to receive rest scan"
    singularity exec /home/rt/singularity-images/murfi2.sif  murfi -f $subj_dir/xml/rtsz_rest.xml
fi


if [ ${step} = stg ]
then
    echo "ready to receive stg localizer scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_stg_localizer_run$run.xml
fi

if [ ${step} = motor ]
then
    echo "ready to receive motor localizer scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_motor_localizer_run$run.xml
fi

if [ ${step} = process_stg_l1 ]
then
    echo "merging selfother run01 to 4d image"
    #fslmerge -tr /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01_bold /home/rt/rtsz/subjects/$subj/img/img-00003-*.nii 1.2
    fslnvols /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01_bold
    echo "merging selfother run02 to 4d image"
    #fslmerge -tr /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-02_bold /home/rt/rtsz/subjects/$subj/img/img-00004-*.nii 1.2
    fslnvols /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-02_bold
    echo "processing l1 selfother"
    source level1_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer 01 ${self_other_script_1_version} 0${self_other_script_1_version_run} &
 source level1_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer 02 ${self_other_script_2_version} 0${self_other_script_2_version_run} &
fi


if [ ${step} = process_stg_l2 ]
then
    if [ -f "/home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-02.feat/thresh_zstat2.nii" ]
    then
    echo "processing l2"
    source level2_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer
    else
    echo "l2 ready"
fi
fi

if [ ${step} = process_stg_cluster ]
then
read -p "Enter z-score to threshold largest cluster to ~100 voxels: "  stg_cluster_threshold
touch "/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_info.txt"
stg_clusterfile=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_info.txt
    fslmaths HarvardOxfordSTG_all.nii -mul /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/thresh_zstat1.nii /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii
    cluster -i /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii -t ${stg_cluster_threshold} -o /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index --osize=/home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/cluster_size --mm> "${stg_clusterfile}"

 cat "${stg_clusterfile}" 
fi

if [ ${step} = process_stg_mask ]
then
read -p "Enter cluster number to create stg mask: "  stg_cluster_index
fslmaths -dt int /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index -thr ${stg_cluster_index} -uthr ${stg_cluster_index} -bin /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni

cp /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni.nii /home/rt/rtsz/subjects/$subj/mask/mni/stg_mni.nii

flirt -in /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni.nii -applyxfm -init /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/stg_mni -paddingsize 0.0 -interp trilinear -ref /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii


fsleyes /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii -cm Gray /home/rt/rtsz/subjects/$subj/mask/mni/stg_mni.nii -cm Green
fi


if [ ${step} = process_rest ]
then
    echo "merging rest run01 to 4d image"
    #fslmerge -tr /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold /home/rt/rtsz/subjects/$subj/img/img-00001-*.nii 1.2
    fslnvols /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold
    echo "merging rest run02 to 4d image"
    #fslmerge -tr /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-02_bold /home/rt/rtsz/subjects/$subj/img/img-00002-*.nii 1.2
    fslnvols /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-02_bold
    echo "running melodic"
    source rsn_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer &
 
fi


if [ ${step} = process_rsn_mask ]
then
touch "/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt"
correlfile=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt

infile=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC.nii
flirt -in ${infile} -ref $FSLDIR/data/standard/MNI152_T1_2mm -applyxfm -mnisqform -out /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii
infile_2mm=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii

matfile=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.mat

examplefuncfile=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.nii
            
yeo7networks=/home/rt/rtsz/scripts/FSL_7networks.nii

split_outfile=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_

dmn_uthresh=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_uthresh.nii
cen_uthresh=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_uthresh.nii
smc_uthresh=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_uthresh.nii

dmn_thresh=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_thresh
cen_thresh=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_thresh
smc_thresh=/home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_thresh

fslcc --noabs -p 3 ${infile_2mm} ${yeo7networks} >>${correlfile}
fslsplit ${infile_2mm} ${split_outfile}

python get_rsn.py ${MURFI_SUBJECT_NAME}


#thresh=500
threshvalue=99.9
#while [$thresh>=100]
#do
#threshvalue=$(($threshvalue +0.01)) | bc
fslstats ${dmn_uthresh} -P $threshvalue >${dmn_thresh}
thresh="$(awk '{print $1}' ${dmn_thresh})"
fslmaths ${dmn_uthresh} -thr ${thresh} -bin ${dmn_thresh} -odt short

fslstats ${cen_uthresh} -P $threshvalue >${cen_thresh}
thresh="$(awk '{print $1}' ${cen_thresh})"
fslmaths ${cen_uthresh} -thr ${thresh} -bin ${cen_thresh} -odt short

fslstats ${smc_uthresh} -P $threshvalue >${smc_thresh}
thresh="$(awk '{print $1}' ${smc_thresh})"
fslmaths ${smc_uthresh} -thr ${thresh} -bin ${smc_thresh} -odt short

cp ${dmn_thresh} /home/rt/rtsz/subjects/$subj/mask/mni/dmn_mni.nii
cp ${cen_thresh} /home/rt/rtsz/subjects/$subj/mask/mni/cen_mni.nii
cp ${smc_thresh} /home/rt/rtsz/subjects/$subj/mask/mni/smc_mni.nii

flirt -in ${dmn_thresh} -applyxfm -init /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/dmn -paddingsize 0.0 -interp trilinear -ref /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii

flirt -in ${cen_thresh} -applyxfm -init /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/cen -paddingsize 0.0 -interp trilinear -ref /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii

flirt -in ${smc_thresh} -applyxfm -init /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/smc -paddingsize 0.0 -interp trilinear -ref /home/rt/rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii



gunzip /home/rt/rtsz/subjects/$subj/mask/dmn.nii
gunzip /home/rt/rtsz/subjects/$subj/mask/cen.nii
gunzip /home/rt/rtsz/subjects/$subj/mask/smc.nii


fsleyes /home/rt/rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func -cm gray /home/rt/rtsz/subjects/$subj/mask/dmn -cm blue /home/rt/rtsz/subjects/$subj/mask/cen -cm red /home/rt/rtsz/subjects/$subj/mask/smc -cm yellow /home/rt/rtsz/subjects/$subj/mask/stg -cm green
fi


