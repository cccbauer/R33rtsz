#!/bin/bash



subject=$1
session=$2
run=$3
data_path=/home/rt/rtsz/subjects/$subject/
	
echo "#!/bin/bash" > ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh

echo "FSF_FILE=${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.fsf" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh

echo "OUTPUTDIR=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_${run}">> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
VOLUMES="$(fslnvols ${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_${run}_bold)"
echo VOLUMES="${VOLUMES}">>${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
#echo "MOTION=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_${run}_bold_refrms.txt" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo "ANAT=${data_path}${subject}/${session}/anat/${subject}_${session}_T1w_std_brain" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo "DATA=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_${run}_bold.nii.gz" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo "EV1=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_${run}_events_self.tsv" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo "EV2=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_${run}_events_other.tsv" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh

echo "cp ${data_path}prov_scripts/template_loaclizer_l1.fsf ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.fsf" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo 'sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
#echo 'sed -ie "s|MOTION|"${MOTION}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo 'sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo 'sed -ie "s|DATA|"${DATA}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo 'sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo 'sed -ie "s|EV1|"${EV1}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
echo 'sed -ie "s|EV2|"${EV2}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh


#uncoment this if you want to run immediately after creating fsf
echo "sbatch --qos=gablab --time=0-05:00:00 --mem=64GB feat ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh" >> ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh

bash ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh

#sbatch --time=3-00:00:00 --mem=32GB feat ${data_path}prov_scripts/${subject}_${session}_${run}_localizer_l1.sh
