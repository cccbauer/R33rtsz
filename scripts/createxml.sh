#!/bin/bash -e

##Input taken: subject_ID##
set -e

subject=${1}
step=${2}


randomized_order=[$run_1,$run_2,$run_3,$run_4,$run_5,$run_6,$run_7,$run_8,$run_9,$run_10,$run_11,$run_12]

arr=($randomized_order)
echo ${arr[1]}
subject_dir=/home/rt/R33rtsz/subjects/

if [ ${subject} = help ]
then
clear
 echo "$(tput setaf 1)USAGE: $(basename $0)  subject_ID setup (just to create subject folders)"
  echo "$(tput setaf 1)USAGE: $(basename $0)  subject_ID nf_order (creates correct order of xml) "
exit
fi



if [ ${step} = setup ]
then
clear
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
file_exists=${subject_dir}${subject}
if [ -e "$file_exists" ] ; then
    read -p "+ file ${subject_dir}$subject already exists.
+ Do you want to override it (y/n) or setup XML order (x)? " choice;
    case "$choice" in 
    y|Y ) rm -r $file_exists ;;
    n|N ) echo "+ exit without change to folder"
          echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++";;
    x|X ) if ! [ -f "${subject_dir}$subject/xml/${subject}_ses-nf_xml_run_order.txt" ]
             then
               echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
		echo "+ can't create XML files, check if 
${subject_dir}$subject/xml/${subject}_ses-nf_xml_run_order.txt 
+ exists.
else:
+ log onto discovery:
+ cd  /work/swglab/data/R33rtsz/scripts
+ python get_XML_order.py [subject-ID]
+ then:
scp <username>@xfer.discovery.neu.edu:/work/swglab/data/R33rtsz/protocols/stimuli/${subject}/${subject}_ses-nf_xml_run_order.txt ${subject_dir}$subject/xml/  "
		echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
          else
              while read run;do
		cp ${subject_dir}$subject/xml/xml_orig/temp_run-0${run:5:1}.xml ${subject_dir}$subject/xml/ses-${run:0:3}_task-transferpre_run-01.xml
		cp ${subject_dir}$subject/xml/xml_orig/temp_run-0${run:8:1}.xml ${subject_dir}$subject/xml/ses-${run:0:3}_task-feedback_run-01.xml
		cp ${subject_dir}$subject/xml/xml_orig/temp_run-0${run:11:1}.xml ${subject_dir}$subject/xml/ses-${run:0:3}_task-feedback_run-02.xml
		cp ${subject_dir}$subject/xml/xml_orig/temp_run-0${run:14:1}.xml ${subject_dir}$subject/xml/ses-${run:0:3}_task-feedback_run-03.xml
		cp ${subject_dir}$subject/xml/xml_orig/temp_run-0${run:17:1}.xml ${subject_dir}$subject/xml/ses-${run:0:3}_task-feedback_run-04.xml
		cp ${subject_dir}$subject/xml/xml_orig/temp_run-0${run:20:1}.xml ${subject_dir}$subject/xml/ses-${run:0:3}_task-transferpost_run-01.xml;done <${subject_dir}$subject/xml/${subject}_ses-nf_xml_run_order.txt

	if [ -f "${subject_dir}$subject/xml/ses-nf4_task-transferpost_run-01.xml" ]
	then
		echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
		echo "+ succesfully created all nf-session XML files for "$subject
		echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
	else
		echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
		echo "+ can't create XML files, check if ${subject_dir}$subject/xml/${subject}_ses-nf_xml_run_order.txt exis"
		echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
	fi
        fi;;

    * ) echo "invalid input";;
    esac
fi
if ! [ -e "$file_exists" ] ; then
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
mkdir -p ${subject_dir}$subject/ses-localizer/fsfs
mkdir -p ${subject_dir}$subject/ses-real/fsfs
mkdir -p ${subject_dir}$subject/ses-sham/fsfs
mkdir -p ${subject_dir}$subject/ses-localizer/analysis
mkdir -p ${subject_dir}$subject/ses-real/analysis
mkdir -p ${subject_dir}$subject/ses-sham/analysis
mkdir ${subject_dir}$subject/rest
mkdir ${subject_dir}$subject/fsfs
#mkdir ${subject_dir}$subject/scripts76
mkdir ${subject_dir}$subject/xml/xml_orig
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "+ created all directories of "$subject
cp ${subject_dir}R33rtsz_template/xml/xml_orig/* ${subject_dir}$subject/xml/xml_orig/
#for file in ${subject_dir}$subject/xml/xml_orig/*.xml
#do
#mv -i "${file}" "${file/temp_R33rtsz/$subject}"
#done

#perl -pi -e "s/test_R33rtsz/$subject/g" ${subject_dir}$subject/xml/xml_orig/*.xml
echo "+ created generic XML files"
echo "+ You are now ready to run localizer scan "
echo "+ or you can set up correct XML order after creating the file on Discovery"
echo "+ re-sun the SETUP step"
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

cp ${subject_dir}$subject/xml/xml_orig/2vol.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/stg_localizer_run1.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/stg_localizer_run2.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/motor_localizer_run1.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rest.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/rtdmn.xml ${subject_dir}$subject/xml/
cp ${subject_dir}$subject/xml/xml_orig/nf_run.xml ${subject_dir}$subject/xml/
#cp ${subject_dir}R33rtsz_template/mask/mni/non_mni.nii.gz $subject_dir$subject/mask/
#rm $subject_dir$subject/xml/xml_orig/*~
fi
fi
