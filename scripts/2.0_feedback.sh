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
    echo "+++ Registering masks to study_ref"
    echo "+++ Ignore Flipping WARNINGS we need LPS/NEUROLOGICAL orientation for murfi feedback!!"

    bet $subj_dir/xfm/study_ref $subj_dir/xfm/study_ref_brain  -f 0.5 -g 0

    # CCCB version (direct flirt from subject functional to MNI structural: step 1)
    # because the images that we get from Prisma through Vsend are in LPS orientation we need to change both our MNI mean image and our mni masks accordingly: 
#   fslswapdim MNI152_T1_2mm.nii.gz x -y z MNI152_T1_2mm_LPS.nii.gz
#   fslorient -forceneurological MNI152_T1_2mm_LPS.nii.gz
#   once the images are in the same orientation we can do registration
    mkdir $subj_dir/xfm/epi2reg
    mkdir $subj_dir/mask/lps
    #reorient highres anat to LPS/Neurological
    
    fslswapdim $subj_dir/anat/sub-${subj}_ses-localizer_T1w_brain.nii.gz x -y z $subj_dir/anat/sub-${subj}_ses-localizer_T1w_lps_brain
    fslorient -forceneurological $subj_dir/anat/sub-${subj}_ses-localizer_T1w_lps_brain
    
    echo "+++ Starting 2-stage-registration"    
    flirt -in MNI152_T1_2mm_LPS_brain.nii.gz -ref $subj_dir/anat/sub-${subj}_ses-localizer_T1w_lps_brain.nii.gz -out $subj_dir/xfm/epi2reg/transf_mni_lps_to_highres_lps_brain -omat $subj_dir/xfm/epi2reg/transf_mni_lps_to_highres_lps_brain.mat
    
   flirt -in $subj_dir/anat/sub-${subj}_ses-localizer_T1w_lps_brain.nii.gz -ref $subj_dir/xfm/study_ref_brain.nii.gz -out $subj_dir/xfm/epi2reg/transf_highres_lps_to_study_ref_brain -omat $subj_dir/xfm/epi2reg/transf_highres_lps_to_study_ref_brain.mat

    convert_xfm -omat $subj_dir/xfm/epi2reg/2stg_transf_mni_lps_to_study_ref_brain.mat -concat $subj_dir/xfm/epi2reg/transf_mni_lps_to_highres_lps_brain.mat $subj_dir/xfm/epi2reg/transf_highres_lps_to_study_ref_brain.mat

    flirt -in MNI152_T1_2mm_LPS_brain.nii.gz -ref $subj_dir/xfm/study_ref_brain.nii.gz -out $subj_dir/xfm/epi2reg/2stg_transf_mni_lps_to_study_ref_brain
    
    for mni_mask in {stg,dmn,cen,smc};do
        fslswapdim $subj_dir/mask/mni/${mni_mask}_mni x -y z $subj_dir/mask/lps/${mni_mask}_mni_lps;done
        fslorient -forceneurological $subj_dir/mask/lps/${mni_mask}_mni_lps
    for mni_mask in {stg,dmn,cen,smc};do
        echo "+++ REGISTERING ${mni_mask} TO study_ref" 

        flirt -in $subj_dir/mask/lps/${mni_mask}_mni_lps -ref $subj_dir/xfm/study_ref_brain -out $subj_dir/mask/${mni_mask} -applyxfm -init  $subj_dir/xfm/epi2reg/2stg_transf_mni_lps_to_study_ref_brain.mat -interp nearestneighbour -datatype short

        #flirt -in $subj_dir/mask/lps/${mni_mask}_mni_lps -ref $subj_dir/xfm/study_ref_brain -out $subj_dir/mask/${mni_mask} -init $subj_dir/xfm/epi2reg/transf_highres_lps_to_study_ref_brain.mat -applyxfm -interp nearestneighbour -datatype short

        gunzip $subj_dir/mask/${mni_mask}.nii.gz
        #rm $subj_dir/mask/${mni_mask}.nii.gz
    done
    cp $subj_dir/mask/dmn.nii $subj_dir/mask/non.nii
    echo "+++ INSPECT"
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    #mango $subj_dir/xfm/study_ref.nii -o $subj_dir/mask/stg.nii 
fi

if [ ${step} = stg ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive stg feedback scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/$subj'_run'$run.xml
fi

if  [ ${step} = rtdmn ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive rtdmn feedback scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/rtsz_rtdmn.xml
fi

if  [ ${step} = smc ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive smc feedback scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/$subj'_run'$run.xml
fi
