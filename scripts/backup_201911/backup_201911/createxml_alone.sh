#!/bin/bash

##Input taken: subject_ID##

subj=$1
subj_dir=/home/rt/rtsz/subjects/$subj

mkdir /home/rt/rtsz/subjects/$subj
mkdir /home/rt/rtsz/subjects/$subj/img
mkdir /home/rt/rtsz/subjects/$subj/log
mkdir /home/rt/rtsz/subjects/$subj/mask
mkdir /home/rt/rtsz/subjects/$subj/mask/mni
mkdir /home/rt/rtsz/subjects/$subj/xfm
mkdir /home/rt/rtsz/subjects/$subj/xml
mkdir -p /home/rt/rtsz/subjects/$subj/ses-localizer/func
mkdir -p /home/rt/rtsz/subjects/$subj/ses-real/func
mkdir -p /home/rt/rtsz/subjects/$subj/ses-sham/func
mkdir /home/rt/rtsz/subjects/$subj/rest
mkdir /home/rt/rtsz/subjects/$subj/fsfs
#mkdir /home/rt/rtsz/subjects/$subj/scripts76
mkdir /home/rt/rtsz/subjects/$subj/xml/xml_orig
echo "created all directories"
cp /home/rt/rtsz/subjects/rtsz_template/xml/xml_orig/* /home/rt/rtsz/subjects/$subj/xml/xml_orig/
for file in /home/rt/rtsz/subjects/$subj/xml/xml_orig/*_rtsz*.xml
do
mv -i "${file}" "${file/temp_rtsz/$subj}"
done

perl -pi -e "s/test_rtsz/$subj/g" /home/rt/rtsz/subjects/$subj/xml/xml_orig/*.xml
echo "created xml files"

cp /home/rt/rtsz/subjects/$subj/xml/xml_orig/rtsz_2vol.xml /home/rt/rtsz/subjects/$subj/xml/
cp /home/rt/rtsz/subjects/$subj/xml/xml_orig/rtsz_stg_localizer_run1.xml /home/rt/rtsz/subjects/$subj/xml/
cp /home/rt/rtsz/subjects/$subj/xml/xml_orig/rtsz_stg_localizer_run2.xml /home/rt/rtsz/subjects/$subj/xml/
cp /home/rt/rtsz/subjects/$subj/xml/xml_orig/rtsz_motor_localizer_run1.xml /home/rt/rtsz/subjects/$subj/xml/
cp /home/rt/rtsz/subjects/$subj/xml/xml_orig/rtsz_rest.xml /home/rt/rtsz/subjects/$subj/xml/
cp /home/rt/rtsz/subjects/$subj/xml/xml_orig/rtsz_rtdmn.xml /home/rt/rtsz/subjects/$subj/xml/
cp /home/rt/rtsz/subjects/rtsz_template/mask/mni/non_mni.nii.gz $subj_dir/mask/
rm $subj_dir/xml/xml_orig/*~
