#!/bin/bash



subject=$1
session=ses-localizer
data_path=/home/rt/rtsz/data/sub-${subject}/${session}/
subject_fsf=/home/rt/rtsz/data/sub-${subject}/${session}/fsfs/
script_path=/home/rt/rtsz/scripts/fsl_scripts/

#run bet
#if ! [ -f "${data_path}anat/sub-${subject}_ses-localizer_T1w_brain.nii.gz" ];then
#   bash run_bet.sh ${subject}
 
#fi

touch ${subject_fsf}sub-${subject}_${session}_rest.sh

echo "#!/bin/bash" > ${subject_fsf}sub-${subject}_${session}_rest.sh

echo "FSF_FILE=${subject_fsf}sub-${subject}_${session}_rest.fsf" >> ${subject_fsf}sub-${subject}_${session}_rest.sh

#echo "OUTPUTDIR=${data_path}func/sub-${subject}_${session}_task-rest">> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo "ANAT=${data_path}anat/sub-${subject}_ses-localizer_T1w_brain.nii.gz" >> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo VOLUMES="${VOLUMES}">>${script_path}sub-${subject}_${session}_rest.sh
echo "DATA1=${data_path}func/sub-${subject}_${session}_task-rest_run-01_bold.nii.gz" >> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo "DATA2=${data_path}func/sub-${subject}_${session}_task-rest_run-02_bold.nii.gz" >> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo "cp ${script_path}rest_template.fsf ${subject_fsf}sub-${subject}_${session}_rest.fsf" >> ${subject_fsf}sub-${subject}_${session}_rest.sh
#echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo 'sed -ie "s|DATA1|"${DATA1}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo 'sed -ie "s|DATA2|"${DATA2}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_rest.sh
echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${subject_fsf}sub-${subject}_${session}_rest.sh


#uncoment this if you want to run immediately after creating fsf
echo "feat ${subject_fsf}sub-${subject}_${session}_rest.fsf" >> ${subject_fsf}sub-${subject}_${session}_rest.sh

source ${subject_fsf}sub-${subject}_${session}_rest.sh
