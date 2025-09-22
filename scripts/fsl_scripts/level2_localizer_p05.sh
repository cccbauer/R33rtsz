#!/bin/bash

data_path=$1
subject=$2
session=$3
	
echo "#!/bin/bash" > ${data_path}prov_scripts/${subject}_${session}_l2.sh

echo "FSF_FILE=${data_path}prov_scripts/${subject}_${session}_l2.fsf" >> ${data_path}prov_scripts/${subject}_${session}_l2.sh

echo "DATA1=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_run-01.feat" >> ${data_path}prov_scripts/${subject}_${session}_l2.sh

echo "DATA2=${data_path}${subject}/${session}/func/${subject}_${session}_task-selfother_run-02.feat" >> ${data_path}prov_scripts/${subject}_${session}_l2.sh

echo "cp ${data_path}prov_scripts/template_localizer_l2_p05.fsf ${data_path}prov_scripts/${subject}_${session}_l2.fsf" >> ${data_path}prov_scripts/${subject}_${session}_l2.sh

echo 'sed -ie "s|DATA1|"${DATA1}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_l2.sh
echo 'sed -ie "s|DATA2|"${DATA2}"|g" $FSF_FILE' >> ${data_path}prov_scripts/${subject}_${session}_l2.sh



#uncoment this if you want to run immediately after creating fsf
echo "sbatch --qos=gablab --time=0-05:00:00 --mem=64GB feat ${data_path}prov_scripts/${subject}_${session}_l2.sh" >> ${data_path}prov_scripts/${subject}_${session}_l2.sh

bash ${data_path}prov_scripts/${subject}_${session}_l2.sh

#sbatch --time=3-00:00:00 --mem=32GB feat ${data_path}prov_scripts/${subject}_${session}_l2.sh
