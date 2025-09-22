#!/bin/bash

##Input taken: subject_ID, Step#, roi, run##

#Step 1: export subjects_dir and subject_name
#Step 2: receive 2 volume scan
#Step 3: create masks
#Step 4: run murfi for realtime

subj=$1
step=$2
run=$3
version=$3
#version_run_number=$5

subj_dir=/home/rt/rtsz/subjects/${subj}/
subject_data_dir=/home/rt/rtsz/data/sub-${subj}/ses-localizer/func/

if [ ${subj} = help ]
then
  echo "$(tput setaf 1)USAGE: $(basename $0) <subject_ID> <process_step> <conditionals>
process steps:
process_stg_l1 <script_version> --> process l1 of run-01 and run-02 according to script version
process_stg_l2                  --> process level 2 of run-01 and run-02
process_stg_mask                --> generates 100 voxel stg mask in MNI space
process_rest			--> generates Resting State components
process_rest_mask		--> generates DMN,CEN,SMC masks in MNI space"
exit
fi


if [ ${step} = process_stg_l1 ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+PROCESSING LEVEL 1 selfother"
    echo "+START at: " $(date)
    echo "+ETA ~30 min."
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    bash l1_localizer.sh ${subj} ses-localizer 01 V${version} 01 &
    bash l1_localizer.sh ${subj} ses-localizer 02 V${version} 02 &
    #source level1_localizer.sh ${subj} ses-localizer 02 V3 01 &
fi


if [ ${step} = process_stg_l2 ]
then
    clear
    if [ -f "${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-02.feat/thresh_zstat2.nii.gz" ]
    then
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+PROCESSING LEVEL 2 selfother "
    echo "+START at: " $(date)
    echo "+ETA ~5 min."
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    source l2_localizer.sh ${subj} ses-localizer &
    else
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "l2 is ready","${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-02.feat/thresh_zstat2.nii.gz"
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
fi
fi

if [ ${step} = process_stg_mask ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+ Generating stg ~100 voxel mask. "
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
#this script generates the 100 voxel mask
python stg_100_get.py ${subj} ${run} #we use run variable for size because we already define it as third input

fsleyes /usr/local/fsl/data/standard/MNI152_T1_2mm_brain.nii.gz /home/rt/rtsz/subjects/${subj}/mask/mni/stg_mni.nii.gz -cm green
fi

if [ ${step} = process_rest ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+RUNNING MELODIC"
    echo "+START at: " $(date)
    echo "+ETA ~50 min."
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ic"
    bash rsn_data_localizer.sh ${subj} ses-localizer &
fi



if [ ${step} = process_rest_mask ]
then
clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+ Generating DMN, CEN and SMC masks. "
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    touch "${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt"
correlfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt

infile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC.nii.gz
flirt -in ${infile} -ref $FSLDIR/data/standard/MNI152_T1_2mm -applyxfm -out ${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii.gz
#infile_2mm=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii.gz

matfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.mat

examplefuncfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.nii.gz
            
yeo7networks=/home/rt/rtsz/scripts/FSL_7networks.nii.gz
HarvardOxfordSTG=/home/rt/rtsz/scripts/HarvardOxfordSTG_all.nii

split_outfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_

dmn_uthresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_uthresh.nii.gz
cen_uthresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_uthresh.nii.gz
smc_uthresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_uthresh.nii.gz

dmn_thresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_thresh.nii.gz
cen_thresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_thresh.nii.gz
smc_thresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_thresh.nii.gz

fslcc --noabs -p 3 ${infile} ${yeo7networks} >>${correlfile}
fslsplit ${infile} ${split_outfile}

python rsn_get.py ${subj}


#Here you can change the size of the DMN/CEN mask
#thresh=500
threshvalue=99.7
#while [$thresh>=100]
#do
#threshvalue=$(($threshvalue +0.01)) | bc
fslstats ${dmn_uthresh} -P $threshvalue >${dmn_thresh}
thresh="$(awk '{print $1}' ${dmn_thresh})"
fslmaths ${dmn_uthresh} -mul /home/rt/rtsz/scripts/mean_brain_mask.nii.gz ${dmn_uthresh}
fslmaths ${dmn_uthresh} -thr ${thresh} -bin ${dmn_thresh} -odt short


fslstats ${cen_uthresh} -P $threshvalue >${cen_thresh}
thresh="$(awk '{print $1}' ${cen_thresh})"
fslmaths ${cen_uthresh} -mul /home/rt/rtsz/scripts/mean_brain_mask.nii.gz ${cen_uthresh}
fslmaths ${cen_uthresh} -thr ${thresh} -bin ${cen_thresh} -odt short


fslstats ${smc_uthresh} -P $threshvalue >${smc_thresh}
thresh="$(awk '{print $1}' ${smc_thresh})"
fslmaths ${smc_uthresh} -mul /home/rt/rtsz/scripts/mean_brain_mask.nii.gz ${smc_uthresh}
fslmaths ${smc_uthresh} -thr ${thresh} #-bin ${smc_thresh} -odt short

#this step is to exclude any stg regions from SMC
fslmaths ${thresh} -mul ${HarvardOxfordSTG} -bin ${smc_thresh} -odt short 

cp ${dmn_thresh} ${subj_dir}mask/mni/dmn_mni.nii.gz
cp ${cen_thresh} ${subj_dir}mask/mni/cen_mni.nii.gz
cp ${smc_thresh} ${subj_dir}mask/mni/smc_mni.nii.gz

fsleyes  mean_brain.nii.gz ${subj_dir}mask/mni/dmn_mni.nii.gz -cm blue ${subj_dir}mask/mni/cen_mni.nii.gz -cm red ${subj_dir}mask/mni/smc_mni.nii.gz -cm green

fi


