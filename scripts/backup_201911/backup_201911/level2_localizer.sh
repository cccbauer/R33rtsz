#!/bin/bash



subject=$1
session=ses-localizer
data_path=/home/rt/rtsz/subjects/$subject
subject_fsf=/home/rt/rtsz/subjects/$subject/fsfs
script_path=/home/rt/rtsz/scripts/fsl_scripts/


echo "#!/bin/bash" > ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh

echo "FSF_FILE=${subject_fsf}/${subject}_${session}_selfother_localizer_l2.fsf" >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh

echo "OUTPUTDIR=${data_path}/ses-localizer/func/${subject}_${session}_task-selfother">> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
VOLUMES="$(fslnvols ${data_path}/ses-localizer/func/${subject}_${session}_task-selfother_bold)"
echo VOLUMES="${VOLUMES}">>${script_path}${subject}_${session}_selfother_localizer_l2.sh
#echo "MOTION=${data_path}${subject}/${session}/ses-localizer/func/${subject}_${session}_task-selfother_${run}_bold_refrms.txt" >> ${data_path}fsl_scripts/${subject}_${session}_selfother_localizer_l2.sh
#echo "ANAT=/home/rt/rtsz/scripts/MNI152_T1_1mm_brain.nii.gz" >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo "DATA1=${data_path}/ses-localizer/func/${subject}_${session}_task-selfother_run-01.feat" >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo "DATA2=${data_path}/ses-localizer/func/${subject}_${session}_task-selfother_run-02.feat" >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo "cp ${script_path}selfother_template_l2.fsf ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.fsf" >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
#echo 'sed -ie "s|MOTION|"${MOTION}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo 'sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo 'sed -ie "s|DATA1|"${DATA1}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
echo 'sed -ie "s|DATA2|"${DATA2}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
#echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh


#uncoment this if you want to run immediately after creating fsf
echo "source ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh" >> ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh

bash ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
feat ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.fsf

#sbatch --time=3-00:00:00 --mem=32GB feat ${subject_fsf}/${subject}_${session}_selfother_localizer_l2.sh
