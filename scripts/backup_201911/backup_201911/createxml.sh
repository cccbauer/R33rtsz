#!/bin/bash

##Input taken: subject_ID##
set -e

subject=$1
step=$2
run1=$3
run2=$4
run3=$5
run4=$6
run5=$7
run6=$8
run7=$9
run8=$10
run9=$11
run10=$12

subject_dir=/home/rt/rtsz/subjects/

if [ -z "$subject" ]; then
  echo "$(tput setaf 1)USAGE: $(basename $0) setup subject_ID (just to create subject folders)"
  echo "$(tput setaf 1)USAGE: $(basename $0) randomize subject_ID <order_of_randomized_runs> [2 5 7 ...]"
  echo "$usage"
  exit 1
fi
if [ -z "$step" ]; then
  echo "$(tput setaf 1)USAGE: $(basename $0) setup subject_ID (just to create subject folders)"
  echo "$(tput setaf 1)USAGE: $(basename $0) randomize subject_ID <order_of_randomized_runs> [2 5 7 ...]"
  echo "$usage"
  exit 1
fi


if [ ${step} = setup ]
then
usage="usage: source $(basename $0) subject_ID"
mkdir ${subject_dir}$subject
mkdir ${subject_dir}$subject/img
mkdir ${subject_dir}$subject/log
mkdir ${subject_dir}$subject/mask
mkdir ${subject_dir}$subject/mask/mni
mkdir ${subject_dir}$subject/xfm
mkdir ${subject_dir}$subject/xml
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
cp ${subject_dir}rtsz_template/mask/mni/non_mni.nii.gz $subject_dir$subject/mask/
rm $subject_dir$subject/xml/xml_orig/*~
fi

if [ ${step} = randomize ]
then
for run_no in {1..10};do
cp ${subject_dir}${subject}/xml/xml_orig/${subject}_run${run_no}.xml ${subject_dir}${subject}/xml/${subject}_run${run_no}.xml

done
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "randomized all xml files "$subject
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
fi

