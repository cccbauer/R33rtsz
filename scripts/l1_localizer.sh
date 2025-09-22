#!/bin/bash



subject=$1
session=ses-localizer
run=$3
version=$4
version_run=$5
data_path=/home/rt/rtsz/data/sub-${subject}/${session}/
subject_fsf=/home/rt/rtsz/data/sub-${subject}/${session}/fsfs/
script_path=/home/rt/rtsz/scripts/fsl_scripts/

#run bet
#if ! [ -f "${data_path}anat/sub-${subject}_ses-localizer_T1w_brain.nii.gz" ];then
#   bash run_bet.sh ${subject}
 
#fi

touch ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh

echo "#!/bin/bash" > ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh

echo "FSF_FILE=${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}_l1.fsf" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh

echo "OUTPUTDIR=${data_path}func/sub-${subject}_${session}_task-selfother_run-${run}">> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
#VOLUMES="$(fslnvols ${data_path}func/sub-${subject}_${session}_task-selfother_run-${run}_bold)"
#echo VOLUMES="${VOLUMES}">>${script_path}${subject}_${session}_task-selfother_run-${run}.sh
#echo "MOTION=${data_path}${subject}${session}/ses-localizer/func/${subject}_${session}_task-selfother_${run}_bold_refrms.txt" >> ${data_path}fsl_scripts${subject}_${session}_task-selfother_run-${run}.sh
echo "ANAT=${data_path}anat/sub-${subject}_ses-localizer_T1w_brain.nii.gz" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo "DATA=${data_path}func/sub-${subject}_${session}_task-selfother_run-${run}_bold.nii.gz" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo "EV1=/home/rt/rtsz/scripts/selfother_eventfiles/${version}/run-${version_run}/self.txt" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo "EV2=/home/rt/rtsz/scripts/selfother_eventfiles/${version}/run-${version_run}/other.txt" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo "cp ${script_path}selfother_template_l1.fsf ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}_l1.fsf" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
#echo 'sed -ie "s|MOTION|"${MOTION}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo 'sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo 'sed -ie "s|DATA|"${DATA}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
#echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo 'sed -ie "s|EV1|"${EV1}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
echo 'sed -ie "s|EV2|"${EV2}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh


#uncoment this if you want to run immediately after creating fsf
echo "feat ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}_l1.fsf" >> ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh

source ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh


#sbatch --time=3-00:00:00 --mem=32GB feat ${subject_fsf}sub-${subject}_${session}_task-selfother_run-${run}.sh
