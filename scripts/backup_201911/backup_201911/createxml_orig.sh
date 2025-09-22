#!/bin/bash

##Input taken: subject_ID##

subj=$1
subj_dir=/home/rt/rtsz/subjects/$subj

mkdir /home/rt/rtsz/subjects/$subj
mkdir /home/rt/rtsz/subjects/$subj/img
mkdir /home/rt/rtsz/subjects/$subj/log
mkdir /home/rt/rtsz/subjects/$subj/mask
mkdir /home/rt/rtsz/subjects/$subj/xfm
mkdir /home/rt/rtsz/subjects/$subj/xml
echo "created all directories"
cp /home/rt/rtsz/subjects/rtsz_template/xml/* /home/rt/rtsz/subjects/$subj/xml/
for file in /home/rt/rtsz/subjects/$subj/xml/*_rtsz*.xml
do
mv -i "${file}" "${file/temp_rtsz/$subj}"
done

perl -pi -e "s/test_rtsz/$subj/g" /home/rt/rtsz/subjects/$subj/xml/*.xml
echo "created xml files"

cp /home/rt/rtsz/subjects/rtsz_template/mask/non_use.nii.gz $subj_dir/mask/
rm $subj_dir/xml/*~
