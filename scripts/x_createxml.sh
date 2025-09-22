#!/bin/bash

##Input taken: subject_ID##
set -e

subject=${1}
step=${2}
run_1=${3}
run_2=${4}
run_3=${5}
run_4=${6}
run_5=${7}
run_6=${8}
run_7=${9}
run_8=${10}
run_9=${11}
run_10=${12}
run_11=${13}
run_12=${14}
group=${15}

randomized_order=[$run_1,$run_2,$run_3,$run_4,$run_5,$run_6,$run_7,$run_8,$run_9,$run_10,$run_11,$run_12]

arr=($randomized_order)
echo ${arr[1]}
subject_dir=/home/rt/rtsz/subjects/

if [ ${subject} = help ]
then
 echo "$(tput setaf 1)USAGE: $(basename $0)  subject_ID setup (just to create subject folders)"
  echo "$(tput setaf 1)USAGE: $(basename $0)  subject_ID randomize <order_of_randomized_runs> [2 5 7 ...]"
exit
fi



if [ ${step} = setup ]
then
clear
usage="usage: source $(basename $0) subject_ID"
mkdir ${subject_dir}$subject
mkdir ${subject_dir}$subject/img
mkdir ${subject_dir}$subject/log
mkdir ${subject_dir}$subject/mask
mkdir ${subject_dir}$subject/mask/mni
mkdir ${subject_dir}$subject/xfm
mkdir ${subject_dir}$subject/xml
mkdir ${subject_dir}$subject/xml/xml_smc
mkdir -p ${subject_dir}$subject/ses-localizer/func
mkdir -p ${subject_dir}$subject/ses-real/func
mkdir -p ${subject_dir}$subject/ses-sham/func
mkdir ${subject_dir}$subject/rest
mkdir ${subject_dir}$subject/fsfs
#mkdir ${subject_dir}$subject/scripts76
mkdir ${subject_dir}$subject/xml/xml_orig
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "created all directories of "$subject
cp ${subject_dir}rtsz_template/xml/xml_orig/* ${subject_dir}$subject/xml/xml_orig/
for file in ${subject_dir}$subject/xml/xml_orig/*_rtsz*.xml
do
mv -i "${file}" "${file/temp_rtsz/$subject}"
done

perl -pi -e "s/test_rtsz/$subject/g" ${subject_dir}$subject/xml/xml_orig/*.xml
echo "created unrandomized xml files"
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

cp ${subject_dir}$subject/xml/xml_orig/rtsz_2vol.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rtsz_stg_localizer_run1.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rtsz_stg_localizer_run2.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rtsz_motor_localizer_run1.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rtsz_rest.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rtsz_rtdmn.xml ${subject_dir}$subject/xml/
#cp ${subject_dir}rtsz_template/mask/mni/non_mni.nii.gz $subject_dir$subject/mask/
rm $subject_dir$subject/xml/xml_orig/*~
fi

if [ ${step} = randomize ]
then

xmls=(1 2 3 4 5 6 7 8 9 10 11 12)
xmls2=($run_1 $run_2 $run_3 $run_4 $run_5 $run_6 $run_7 $run_8 $run_9 $run_10 $run_11 $run_12)

for index in ${!xmls[@]}; do 
   echo ${xmls2[$index]} ${index}
   cp ${subject_dir}${subject}/xml/xml_orig/${subject}_run${xmls[$index]}.xml ${subject_dir}${subject}/xml/${subject}_run${xmls2[$index]}.xml
done
clear
if [ ${step} = randomize ]
then

xmls=(1 2 3 4 5 6 7 8 9 10 11 12)
xmls2=($run_1 $run_2 $run_3 $run_4 $run_5 $run_6 $run_7 $run_8 $run_9 $run_10 $run_11 $run_12)

for index in ${!xmls[@]}; do 
   echo ${xmls2[$index]} ${index}
   cp ${subject_dir}${subject}/xml/xml_orig/${subject}_run${xmls[$index]}.xml ${subject_dir}${subject}/xml/${subject}_run${xmls2[$index]}.xml
done

#if [ ${step} = randomize ]
#then
#	if [ ${group} = real ]
#	then
#		xmls1=(1 2 3 4 5 6 7 8 9 10 11 12)
#		xmls_stg=($run_1 $run_2 $run_3 $run_4 $run_5 $run_6 $run_7 $run_8 $run_9 $run_10 $run_11 $run_12)
#		for index in ${!xmls1[@]}; do 
#			echo ${xmls_stg[$index]} ${index}
#			cp ${subject_dir}${subject}/xml/xml_stg/${subject}_run${xmls1[$index]}.xml ${subject_dir}${subject}/xml/${subject}_run${xmls_stg[$index]}.xml;done	
#	else [ ${group} = sham ]
#		xmls1=(1 2 3 4 5 6)
#		xmls2=(7 8 9 10 11 12)
#		xmls_smc=($run_1 $run_2 $run_3 $run_4 $run_5 $run_6)
#		xmls_stg=($run_7 $run_8 $run_9 $run_10 $run_11 $run_12)
#		for index in ${!xmls1[@]}; do 
#		   echo ${xmls_smc[$index]} ${index}
#		   cp ${subject_dir}${subject}/xml/xml_smc/${subject}_run${xmls1[$index]}.xml ${subject_dir}${subject}/xml/${subject}_run${xmls_smc[$index]}.xml;done
#		for index in ${!xmls2[@]}; do 
#		   echo ${xmls_stg[$index]} ${index}
#		   cp ${subject_dir}${subject}/xml/xml_stg/${subject}_run${xmls1[$index]}.xml ${subject_dir}${subject}/xml/${subject}_run${xmls_stg[$index]}.xml;done
#	fi
clear
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "randomized all xml files for "$subject
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
fi

