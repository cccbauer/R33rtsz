#!/bin/bash
FSF_FILE=/home/rt/rtsz/scripts/fsl_scripts/test_ses-localizer_02_localizer_l1.fsf
OUTPUTDIR=/home/rt/rtsz/subjects/test/func/test_ses-localizer_task-selfother_run-02
ANAT=/home/rt/rtsz/scripts/MNI152_T1_1mm_brain.nii.gz
DATA=/home/rt/rtsz/subjects/test/func/test_ses-localizer_task-selfother_run-02_bold.nii.gz
EV1=/home/rt/rtsz/scripts/selfother_eventfiles/V1/run-02/self.txt
EV2=/home/rt/rtsz/scripts/selfother_eventfiles/V1/run-02/other.txt
cp /home/rt/rtsz/scripts/fsl_scripts/selfother_template_l1.fsf /home/rt/rtsz/scripts/fsl_scripts/test_ses-localizer_02_localizer_l1.fsf
sed -ie "s|OUTPUTDIR|"${OUTPUTDIR}"|g" $FSF_FILE
sed -ie "s|VOLUMES|"${VOLUMES}"|g" $FSF_FILE
sed -ie "s|DATA|"${DATA}"|g" $FSF_FILE
sed -ie "s|ANAT|"${ANAT}"|g" $FSF_FILE
sed -ie "s|EV1|"${EV1}"|g" $FSF_FILE
sed -ie "s|EV2|"${EV2}"|g" $FSF_FILE
feat /home/rt/rtsz/scripts/fsl_scripts/test_ses-localizer_02_localizer_l1.sh
