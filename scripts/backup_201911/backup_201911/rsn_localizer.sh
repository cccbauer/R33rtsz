#!/bin/bash



subject=$1
session=ses-localizer
data_path=/home/rt/rtsz/subjects/$subject
subject_fsf=/home/rt/rtsz/subjects/$subject/fsfs
script_path=/home/rt/rtsz/scripts/fsl_scripts/


echo "#!/bin/bash" > ${subject_fsf}/${subject}_${session}_rsn_localizer.sh

echo "FSF_FILE=${subject_fsf}/${subject}_${session}_rsn_localizer.fsf" >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh

#echo "OUTPUTDIR=${data_path}/ses-localizer/func/${subject}_${session}_task-rest">> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
VOLUMES="$(fslnvols ${data_path}/ses-localizer/func/${subject}_${session}_task-rest_bold)"
echo VOLUMES="${VOLUMES}">>${script_path}${subject}_${session}_rsn_localizer.sh
#echo "MOTION=${data_path}${subject}/${session}/ses-localizer/func/${subject}_${session}_task-rest_${run}_bold_refrms.txt" >> ${data_path}fsl_scripts/${subject}_${session}_rsn_localizer.sh
#echo "ANAT=/home/rt/rtsz/scripts/MNI152_T1_1mm_brain.nii.gz" >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
echo "DATA1=${data_path}/ses-localizer/func/${subject}_${session}_task-rest_run-01_bold.nii.gz" >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
echo "DATA2=${data_path}/ses-localizer/func/${subject}_${session}_task-rest_run-02_bold.nii.gz" >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
echo "cp ${script_path}rest_template.fsf ${subject_fsf}/${subject}_${session}_rsn_localizer.fsf" >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
#echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
#echo 'sed -ie "s|MOTION|"${MOTION}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
echo 'sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
echo 'sed -ie "s|DATA1|"${DATA1}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
echo 'sed -ie "s|DATA2|"${DATA2}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
#echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh


#uncoment this if you want to run immediately after creating fsf
echo "source ${subject_fsf}/${subject}_${session}_rsn_localizer.sh" >> ${subject_fsf}/${subject}_${session}_rsn_localizer.sh

bash ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
feat ${subject_fsf}/${subject}_${session}_rsn_localizer.fsf

#sbatch --time=3-00:00:00 --mem=32GB feat ${subject_fsf}/${subject}_${session}_rsn_localizer.sh
