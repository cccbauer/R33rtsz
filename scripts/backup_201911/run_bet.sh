#!/bin/bash

subject=$1
session=ses-localizer
data_path=/home/rt/rtsz/data/sub-${subject}/

/usr/share/fsl/5.0/bin/bet ${data_path}${session}/anat/sub-${subject}_${session}_T1w ${data_path}${session}/anat/sub-${subject}_${session}_T1w_brain -R -f 0.5 -g 0

