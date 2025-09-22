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


if [ ${step} = process_stg_l1 ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+PROCESSING LEVEL 1 selfother"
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
    echo "+ETA ~5 min."
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    source l2_localizer.sh ${subj} ses-localizer &
    else
    echo "l2 ready","${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-02.feat/thresh_zstat2.nii.gz.gz"
fi
fi

if [ ${step} = process_stg_cluster ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    read -p "+ Enter z-score to threshold largest cluster to ~100 voxels: "  stg_cluster_threshold
    touch "${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_info.txt"
stg_clusterfile=${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_info.txt
    fslmaths HarvardOxfordSTG_all.nii.gz -mul ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/thresh_zstat1.nii.gz ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii.gz
    cluster -i ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii.gz -t ${stg_cluster_threshold} -o ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index --osize=${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/cluster_size --mm> "${stg_clusterfile}"

 cat "${stg_clusterfile}" 
	
fi

if [ ${step} = process_stg_mask ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    read -p "+Enter cluster number to create stg mask: "  stg_cluster_index
fslmaths -dt int ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index -thr ${stg_cluster_index} -uthr ${stg_cluster_index} -bin ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni

cp ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni.nii.gz ${subj_dir}mask/mni/stg_mni.nii.gz

flirt -in ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni.nii.gz -applyxfm -init ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother.gfeat/cope1.feat/stg_example_func -paddingsize 0.0 -interp nearestneighbour -ref ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz

mango  ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz ${subj_dir}mask/mni/stg_example_func.nii.gz
fi


if [ ${step} = process_rest ]
then
    clear
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "+RUNNING MELODIC"
    echo "+ETA ~50 min."
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ic"
    bash rsn_data_localizer.sh ${subj} ses-localizer &
fi


if [ ${step} = process_rest_mask ]
then
touch "${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt"
correlfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt

infile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC.nii.gz
flirt -in ${infile} -ref $FSLDIR/data/standard/MNI152_T1_2mm -applyxfm -out ${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii.gz
#infile_2mm=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii.gz

matfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.mat

examplefuncfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.nii.gz
            
yeo7networks=/home/rt/rtsz/scripts/FSL_7networks.nii.gz

split_outfile=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_

dmn_uthresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_uthresh.nii.gz
cen_uthresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_uthresh.nii.gz
smc_uthresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_uthresh.nii.gz

dmn_thresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_thresh.nii.gz
cen_thresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_thresh.nii.gz
smc_thresh=${subject_data_dir}sub-${subj}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_thresh.nii.gz

fslcc --noabs -p 3 ${infile} ${yeo7networks} >>${correlfile}
fslsplit ${infile} ${split_outfile}

python get_rsn_data.py ${subj}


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

cp ${dmn_thresh} ${subj_dir}mask/mni/dmn_mni.nii.gz
cp ${cen_thresh} ${subj_dir}mask/mni/cen_mni.nii.gz
cp ${smc_thresh} ${subj_dir}mask/mni/smc_mni.nii.gz

flirt -in ${dmn_thresh} -applyxfm -init ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out ${subj_dir}mask/dmn -paddingsize 0.0 -interp trilinear -ref ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz

flirt -in ${cen_thresh} -applyxfm -init ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out ${subj_dir}mask/cen -paddingsize 0.0 -interp trilinear -ref ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz

flirt -in ${smc_thresh} -applyxfm -init ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out ${subj_dir}mask/smc -paddingsize 0.0 -interp trilinear -ref ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz



gunzip ${subj_dir}mask/dmn.nii.gz
gunzip ${subj_dir}mask/cen.nii.gz
gunzip ${subj_dir}mask/smc.nii.gz


mango  ${subject_data_dir}sub-${subj}_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz #-o ${subj_dir}mask/dmn.nii -cm blue ${subj_dir}mask/cen.nii -o ${subj_dir}mask/smc.nii -cm yellow ${subj_dir}mask/stg.nii
fi


