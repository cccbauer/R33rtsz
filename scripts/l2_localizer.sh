#!/bin/bash



subject=$1
session=ses-localizer
data_path=/home/rt/rtsz/data/sub-${subject}/${session}/
subject_fsf=/home/rt/rtsz/data/sub-${subject}/${session}/fsfs/
script_path=/home/rt/rtsz/scripts/fsl_scripts/



touch ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh


echo "#!/bin/bash" > ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh

echo "FSF_FILE=${subject_fsf}sub-${subject}_${session}_selfother_localizer_l2.fsf" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh

echo "OUTPUTDIR=${data_path}func/sub-${subject}_${session}_task-selfother">> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
VOLUMES="$(fslnvols ${data_path}func/sub-${subject}_${session}_task-selfother_bold)"
echo VOLUMES="${VOLUMES}">>${script_path}sub-${subject}_${session}_task-selfother_l2.sh
echo "DATA1=${data_path}func/sub-${subject}_${session}_task-selfother_run-01.feat" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
echo "DATA2=${data_path}func/sub-${subject}_${session}_task-selfother_run-02.feat" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
echo "cp ${script_path}selfother_template_l2.fsf ${subject_fsf}/sub-${subject}_${session}_selfother_localizer_l2.fsf" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
#echo 'sed -ie "s|MOTION|"${MOTION}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
echo 'sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
echo 'sed -ie "s|DATA1|"${DATA1}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
echo 'sed -ie "s|DATA2|"${DATA2}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
#echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh


#uncoment this if you want to run immediately after creating fsf
echo "feat ${subject_fsf}sub-${subject}_${session}_selfother_localizer_l2.fsf" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh

bash ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh


#sbatch --time=3-00:00:00 --mem=32GB feat ${subject_fsf}sub-${subject}_${session}_task-selfother_l2.sh
