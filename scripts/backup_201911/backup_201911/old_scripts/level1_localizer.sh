#!/bin/bash



subject=$1
session=ses-localizer
run=$3
version=$4
version_run=$5
data_path=/home/rt/rtsz/subjects/$subject
subject_fsf=/home/rt/rtsz/subjects/$subject/fsfs
script_path=/home/rt/rtsz/scripts/fsl_scripts/


echo "#!/bin/bash" > ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh

echo "FSF_FILE=${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.fsf" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh

echo "OUTPUTDIR=${data_path}/ses-localizer/func/${subject}_${session}_task-selfother_run-${run}">> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
VOLUMES="$(fslnvols ${data_path}/ses-localizer/func/${subject}_${session}_task-selfother_run-${run}_bold)"
echo VOLUMES="${VOLUMES}">>${script_path}${subject}_${session}_run-${run}_localizer_l1.sh
#echo "MOTION=${data_path}${subject}/${session}/ses-localizer/func/${subject}_${session}_task-selfother_${run}_bold_refrms.txt" >> ${data_path}fsl_scripts/${subject}_${session}_run-${run}_localizer_l1.sh
#echo "ANAT=/home/rt/rtsz/scripts/MNI152_T1_1mm_brain.nii.gz" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo "DATA=${data_path}/ses-localizer/func/${subject}_${session}_task-selfother_run-${run}_bold.nii.gz" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo "EV1=/home/rt/rtsz/scripts/selfother_eventfiles/${version}/run-${version_run}/self.txt" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo "EV2=/home/rt/rtsz/scripts/selfother_eventfiles/${version}/run-${version_run}/other.txt" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo "cp ${script_path}selfother_template_run-${run}.fsf ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.fsf" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
#echo 'sed -ie "s|MOTION|"${MOTION}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo 'sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo 'sed -ie "s|DATA|"${DATA}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
#echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo 'sed -ie "s|EV1|"${EV1}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
echo 'sed -ie "s|EV2|"${EV2}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh


#uncoment this if you want to run immediately after creating fsf
echo "source ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh" >> ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh

bash ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
feat ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.fsf

#sbatch --time=3-00:00:00 --mem=32GB feat ${subject_fsf}/${subject}_${session}_run-${run}_localizer_l1.sh
