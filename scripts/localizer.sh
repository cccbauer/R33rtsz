#!/bin/bash

##Input taken: subject_ID, Step#, roi, run##

#Step 1: export subjects_dir and subject_name
#Step 2: receive 2 volume scan
#Step 3: create masks
#Step 4: run murfi for realtime

subj=$1
step=$2
run=$3
version=$4
version_run_number=$5

subj_dir=/home/rt/R33rtsz/subjects/$subj

export MURFI_SUBJECT_NAME=$subj

if [ ${subj} = help ]
then

 echo "$(tput setaf 1)USAGE: $(basename $0)  <subject_ID> <step> <run> [run (i.e. 1,2 3...) just for stg,rest,motor]"
exit
fi

if [ ${step} = setup ]
then
clear
    echo export MURFI_SUBJECTS_DIR=/home/rt/R33rtsz/subjects/
    echo export MURFI_SUBJECT_NAME=$subj
    echo $MURFI_SUBJECT_NAME
    echo $MURFI_SUBJECTS_DIR
    #echo "disabling wireless internet"
    #ifdown wlan0
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "checking the presence of scanner and stim computer"
    ping -c 3 192.168.2.1 
    ping -c 3 192.168.2.6
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
fi 
  
if [ ${step} = 2vol ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive 2 volume scan"
#singularity exec /home/rt/murfi2.sif
   singularity exec /home/rt/singularity-images/murfi2.sif  murfi -f $subj_dir/xml/2vol.xml
fi

if [ ${step} = rest ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive rest scan"
    singularity exec /home/rt/singularity-images/murfi2.sif  murfi -f $subj_dir/xml/rest.xml
fi


if [ ${step} = stg ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive stg localizer scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/stg_localizer_run$run.xml
fi

if [ ${step} = motor ]
then
clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "ready to receive motor localizer scan"
    singularity exec /home/rt/singularity-images/murfi2.sif murfi -f $subj_dir/xml/motor_localizer_run$run.xml
fi

if [ ${step} = process_stg_l1 ]
then


clear
    echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "moving resting state run to analysis folder"
    cp $subj_dir/img/img-00001-00001.nii  $subj_dir/ses-localizer/func/$subj'_'$ses'task-selfother_run-01_bold'.nii.gz
    #yes n | gzip $subj_dir/ses-localizer/func/$subj'_'$ses'task-selfother_run-01_bold'.nii

    fslmerge -tr $subj_dir/ses-localizer/func/$subj'_'$ses'task-selfother_run-01_bold'.nii.gz  $subj_dir/img/img-00000-00002.nii $subj_dir/img/img-00000-00003.nii $subj_dir/img/img-00000-00004.nii $subj_dir/img/img-00000-00005.nii $subj_dir/img/img-00000-00006.nii $subj_dir/img/img-00000-00007.nii $subj_dir/img/img-00000-00008.nii $subj_dir/img/img-00000-00009.nii $subj_dir/img/img-00000-00010.nii $subj_dir/img/img-00000-00011.nii $subj_dir/img/img-00000-00012.nii $subj_dir/img/img-00000-00013.nii $subj_dir/img/img-00000-00014.nii $subj_dir/img/img-00000-00015.nii $subj_dir/img/img-00000-00016.nii $subj_dir/img/img-00000-00017.nii $subj_dir/img/img-00000-00018.nii $subj_dir/img/img-00000-00019.nii $subj_dir/img/img-00000-00020.nii $subj_dir/img/img-00000-00021.nii $subj_dir/img/img-00000-00022.nii $subj_dir/img/img-00000-00023.nii $subj_dir/img/img-00000-00024.nii $subj_dir/img/img-00000-00025.nii $subj_dir/img/img-00000-00026.nii $subj_dir/img/img-00000-00027.nii $subj_dir/img/img-00000-00028.nii $subj_dir/img/img-00000-00029.nii $subj_dir/img/img-00000-00030.nii $subj_dir/img/img-00000-00031.nii $subj_dir/img/img-00000-00032.nii $subj_dir/img/img-00000-00033.nii $subj_dir/img/img-00000-00034.nii $subj_dir/img/img-00000-00035.nii $subj_dir/img/img-00000-00036.nii $subj_dir/img/img-00000-00037.nii $subj_dir/img/img-00000-00038.nii $subj_dir/img/img-00000-00039.nii $subj_dir/img/img-00000-00040.nii $subj_dir/img/img-00000-00041.nii $subj_dir/img/img-00000-00042.nii $subj_dir/img/img-00000-00043.nii $subj_dir/img/img-00000-00044.nii $subj_dir/img/img-00000-00045.nii $subj_dir/img/img-00000-00046.nii $subj_dir/img/img-00000-00047.nii $subj_dir/img/img-00000-00048.nii $subj_dir/img/img-00000-00049.nii $subj_dir/img/img-00000-00050.nii $subj_dir/img/img-00000-00051.nii $subj_dir/img/img-00000-00052.nii $subj_dir/img/img-00000-00053.nii $subj_dir/img/img-00000-00054.nii $subj_dir/img/img-00000-00055.nii $subj_dir/img/img-00000-00056.nii $subj_dir/img/img-00000-00057.nii $subj_dir/img/img-00000-00058.nii $subj_dir/img/img-00000-00059.nii $subj_dir/img/img-00000-00060.nii $subj_dir/img/img-00000-00061.nii $subj_dir/img/img-00000-00062.nii $subj_dir/img/img-00000-00063.nii $subj_dir/img/img-00000-00064.nii $subj_dir/img/img-00000-00065.nii $subj_dir/img/img-00000-00066.nii $subj_dir/img/img-00000-00067.nii $subj_dir/img/img-00000-00068.nii $subj_dir/img/img-00000-00069.nii $subj_dir/img/img-00000-00070.nii $subj_dir/img/img-00000-00071.nii $subj_dir/img/img-00000-00072.nii $subj_dir/img/img-00000-00073.nii $subj_dir/img/img-00000-00074.nii $subj_dir/img/img-00000-00075.nii $subj_dir/img/img-00000-00076.nii $subj_dir/img/img-00000-00077.nii $subj_dir/img/img-00000-00078.nii $subj_dir/img/img-00000-00079.nii $subj_dir/img/img-00000-00080.nii $subj_dir/img/img-00000-00081.nii $subj_dir/img/img-00000-00082.nii $subj_dir/img/img-00000-00083.nii $subj_dir/img/img-00000-00084.nii $subj_dir/img/img-00000-00085.nii $subj_dir/img/img-00000-00086.nii $subj_dir/img/img-00000-00087.nii $subj_dir/img/img-00000-00088.nii $subj_dir/img/img-00000-00089.nii $subj_dir/img/img-00000-00090.nii $subj_dir/img/img-00000-00091.nii $subj_dir/img/img-00000-00092.nii $subj_dir/img/img-00000-00093.nii $subj_dir/img/img-00000-00094.nii $subj_dir/img/img-00000-00095.nii $subj_dir/img/img-00000-00096.nii $subj_dir/img/img-00000-00097.nii $subj_dir/img/img-00000-00098.nii $subj_dir/img/img-00000-00099.nii $subj_dir/img/img-00000-00100.nii $subj_dir/img/img-00000-00101.nii $subj_dir/img/img-00000-00102.nii $subj_dir/img/img-00000-00103.nii $subj_dir/img/img-00000-00104.nii $subj_dir/img/img-00000-00105.nii $subj_dir/img/img-00000-00106.nii $subj_dir/img/img-00000-00107.nii $subj_dir/img/img-00000-00108.nii $subj_dir/img/img-00000-00109.nii $subj_dir/img/img-00000-00110.nii $subj_dir/img/img-00000-00111.nii $subj_dir/img/img-00000-00112.nii $subj_dir/img/img-00000-00113.nii $subj_dir/img/img-00000-00114.nii $subj_dir/img/img-00000-00115.nii $subj_dir/img/img-00000-00116.nii $subj_dir/img/img-00000-00117.nii $subj_dir/img/img-00000-00118.nii $subj_dir/img/img-00000-00119.nii $subj_dir/img/img-00000-00120.nii $subj_dir/img/img-00000-00121.nii $subj_dir/img/img-00000-00122.nii $subj_dir/img/img-00000-00123.nii $subj_dir/img/img-00000-00124.nii $subj_dir/img/img-00000-00125.nii $subj_dir/img/img-00000-00126.nii $subj_dir/img/img-00000-00127.nii $subj_dir/img/img-00000-00128.nii $subj_dir/img/img-00000-00129.nii $subj_dir/img/img-00000-00130.nii $subj_dir/img/img-00000-00131.nii $subj_dir/img/img-00000-00132.nii $subj_dir/img/img-00000-00133.nii $subj_dir/img/img-00000-00134.nii $subj_dir/img/img-00000-00135.nii $subj_dir/img/img-00000-00136.nii $subj_dir/img/img-00000-00137.nii $subj_dir/img/img-00000-00138.nii $subj_dir/img/img-00000-00139.nii $subj_dir/img/img-00000-00140.nii $subj_dir/img/img-00000-00141.nii $subj_dir/img/img-00000-00142.nii $subj_dir/img/img-00000-00143.nii $subj_dir/img/img-00000-00144.nii $subj_dir/img/img-00000-00145.nii $subj_dir/img/img-00000-00146.nii $subj_dir/img/img-00000-00147.nii $subj_dir/img/img-00000-00148.nii $subj_dir/img/img-00000-00149.nii $subj_dir/img/img-00000-00150.nii $subj_dir/img/img-00000-00151.nii $subj_dir/img/img-00000-00152.nii $subj_dir/img/img-00000-00153.nii $subj_dir/img/img-00000-00154.nii $subj_dir/img/img-00000-00155.nii $subj_dir/img/img-00000-00156.nii $subj_dir/img/img-00000-00157.nii $subj_dir/img/img-00000-00158.nii $subj_dir/img/img-00000-00159.nii $subj_dir/img/img-00000-00160.nii $subj_dir/img/img-00000-00161.nii $subj_dir/img/img-00000-00162.nii $subj_dir/img/img-00000-00163.nii $subj_dir/img/img-00000-00164.nii $subj_dir/img/img-00000-00165.nii $subj_dir/img/img-00000-00166.nii $subj_dir/img/img-00000-00167.nii $subj_dir/img/img-00000-00168.nii $subj_dir/img/img-00000-00169.nii $subj_dir/img/img-00000-00170.nii $subj_dir/img/img-00000-00171.nii $subj_dir/img/img-00000-00172.nii $subj_dir/img/img-00000-00173.nii $subj_dir/img/img-00000-00174.nii $subj_dir/img/img-00000-00175.nii $subj_dir/img/img-00000-00176.nii $subj_dir/img/img-00000-00177.nii $subj_dir/img/img-00000-00178.nii $subj_dir/img/img-00000-00179.nii $subj_dir/img/img-00000-00180.nii $subj_dir/img/img-00000-00181.nii $subj_dir/img/img-00000-00182.nii $subj_dir/img/img-00000-00183.nii $subj_dir/img/img-00000-00184.nii $subj_dir/img/img-00000-00185.nii $subj_dir/img/img-00000-00186.nii $subj_dir/img/img-00000-00187.nii $subj_dir/img/img-00000-00188.nii $subj_dir/img/img-00000-00189.nii $subj_dir/img/img-00000-00190.nii $subj_dir/img/img-00000-00191.nii $subj_dir/img/img-00000-00192.nii $subj_dir/img/img-00000-00193.nii $subj_dir/img/img-00000-00194.nii $subj_dir/img/img-00000-00195.nii $subj_dir/img/img-00000-00196.nii $subj_dir/img/img-00000-00197.nii $subj_dir/img/img-00000-00198.nii $subj_dir/img/img-00000-00199.nii $subj_dir/img/img-00000-00200.nii $subj_dir/img/img-00000-00201.nii $subj_dir/img/img-00000-00202.nii $subj_dir/img/img-00000-00203.nii $subj_dir/img/img-00000-00204.nii $subj_dir/img/img-00000-00205.nii $subj_dir/img/img-00000-00206.nii $subj_dir/img/img-00000-00207.nii $subj_dir/img/img-00000-00208.nii $subj_dir/img/img-00000-00209.nii $subj_dir/img/img-00000-00210.nii $subj_dir/img/img-00000-00211.nii $subj_dir/img/img-00000-00212.nii $subj_dir/img/img-00000-00213.nii $subj_dir/img/img-00000-00214.nii $subj_dir/img/img-00000-00215.nii $subj_dir/img/img-00000-00216.nii $subj_dir/img/img-00000-00217.nii $subj_dir/img/img-00000-00218.nii $subj_dir/img/img-00000-00219.nii $subj_dir/img/img-00000-00220.nii $subj_dir/img/img-00000-00221.nii $subj_dir/img/img-00000-00222.nii $subj_dir/img/img-00000-00223.nii $subj_dir/img/img-00000-00224.nii $subj_dir/img/img-00000-00225.nii 1.2

#$subj_dir/img/img-00001-00222.nii $subj_dir/img/img-00001-00223.nii $subj_dir/img/img-00001-00224.nii $subj_dir/img/img-00001-00225.nii $subj_dir/img/img-00001-00226.nii $subj_dir/img/img-00001-00227.nii $subj_dir/img/img-00001-00228.nii $subj_dir/img/img-00001-00229.nii $subj_dir/img/img-00001-00230.nii $subj_dir/img/img-00001-00231.nii $subj_dir/img/img-00001-00232.nii $subj_dir/img/img-00001-00233.nii $subj_dir/img/img-00001-00234.nii $subj_dir/img/img-00001-00235.nii $subj_dir/img/img-00001-00236.nii $subj_dir/img/img-00001-00237.nii $subj_dir/img/img-00001-00238.nii $subj_dir/img/img-00001-00239.nii $subj_dir/img/img-00001-00240.nii $subj_dir/img/img-00001-00241.nii $subj_dir/img/img-00001-00242.nii $subj_dir/img/img-00001-00243.nii $subj_dir/img/img-00001-00244.nii $subj_dir/img/img-00001-00245.nii $subj_dir/img/img-00001-00246.nii $subj_dir/img/img-00001-00247.nii $subj_dir/img/img-00001-00248.nii $subj_dir/img/img-00001-00249.nii


    cp $subj_dir/img/img-00002-00001.nii  $subj_dir/ses-localizer/func/$subj'_'$ses'task-selfother_run-02_bold'.nii.gz
    #yes n | gzip $subj_dir/ses-localizer/func/$subj'_'$ses'task-selfother_run-02_bold'.nii

    fslmerge -tr $subj_dir/ses-localizer/func/$subj'_'$ses'task-selfother_run-02_bold'.nii.gz $subj_dir/img/img-00001-00001.nii $subj_dir/img/img-00001-00002.nii $subj_dir/img/img-00001-00003.nii $subj_dir/img/img-00001-00004.nii $subj_dir/img/img-00001-00005.nii $subj_dir/img/img-00001-00006.nii $subj_dir/img/img-00001-00007.nii $subj_dir/img/img-00001-00008.nii $subj_dir/img/img-00001-00009.nii $subj_dir/img/img-00001-00010.nii $subj_dir/img/img-00001-00011.nii $subj_dir/img/img-00001-00012.nii $subj_dir/img/img-00001-00013.nii $subj_dir/img/img-00001-00014.nii $subj_dir/img/img-00001-00015.nii $subj_dir/img/img-00001-00016.nii $subj_dir/img/img-00001-00017.nii $subj_dir/img/img-00001-00018.nii $subj_dir/img/img-00001-00019.nii $subj_dir/img/img-00001-00020.nii $subj_dir/img/img-00001-00021.nii $subj_dir/img/img-00001-00022.nii $subj_dir/img/img-00001-00023.nii $subj_dir/img/img-00001-00024.nii $subj_dir/img/img-00001-00025.nii $subj_dir/img/img-00001-00026.nii $subj_dir/img/img-00001-00027.nii $subj_dir/img/img-00001-00028.nii $subj_dir/img/img-00001-00029.nii $subj_dir/img/img-00001-00030.nii $subj_dir/img/img-00001-00031.nii $subj_dir/img/img-00001-00032.nii $subj_dir/img/img-00001-00033.nii $subj_dir/img/img-00001-00034.nii $subj_dir/img/img-00001-00035.nii $subj_dir/img/img-00001-00036.nii $subj_dir/img/img-00001-00037.nii $subj_dir/img/img-00001-00038.nii $subj_dir/img/img-00001-00039.nii $subj_dir/img/img-00001-00040.nii $subj_dir/img/img-00001-00041.nii $subj_dir/img/img-00001-00042.nii $subj_dir/img/img-00001-00043.nii $subj_dir/img/img-00001-00044.nii $subj_dir/img/img-00001-00045.nii $subj_dir/img/img-00001-00046.nii $subj_dir/img/img-00001-00047.nii $subj_dir/img/img-00001-00048.nii $subj_dir/img/img-00001-00049.nii $subj_dir/img/img-00001-00050.nii $subj_dir/img/img-00001-00051.nii $subj_dir/img/img-00001-00052.nii $subj_dir/img/img-00001-00053.nii $subj_dir/img/img-00001-00054.nii $subj_dir/img/img-00001-00055.nii $subj_dir/img/img-00001-00056.nii $subj_dir/img/img-00001-00057.nii $subj_dir/img/img-00001-00058.nii $subj_dir/img/img-00001-00059.nii $subj_dir/img/img-00001-00060.nii $subj_dir/img/img-00001-00061.nii $subj_dir/img/img-00001-00062.nii $subj_dir/img/img-00001-00063.nii $subj_dir/img/img-00001-00064.nii $subj_dir/img/img-00001-00065.nii $subj_dir/img/img-00001-00066.nii $subj_dir/img/img-00001-00067.nii $subj_dir/img/img-00001-00068.nii $subj_dir/img/img-00001-00069.nii $subj_dir/img/img-00001-00070.nii $subj_dir/img/img-00001-00071.nii $subj_dir/img/img-00001-00072.nii $subj_dir/img/img-00001-00073.nii $subj_dir/img/img-00001-00074.nii $subj_dir/img/img-00001-00075.nii $subj_dir/img/img-00001-00076.nii $subj_dir/img/img-00001-00077.nii $subj_dir/img/img-00001-00078.nii $subj_dir/img/img-00001-00079.nii $subj_dir/img/img-00001-00080.nii $subj_dir/img/img-00001-00081.nii $subj_dir/img/img-00001-00082.nii $subj_dir/img/img-00001-00083.nii $subj_dir/img/img-00001-00084.nii $subj_dir/img/img-00001-00085.nii $subj_dir/img/img-00001-00086.nii $subj_dir/img/img-00001-00087.nii $subj_dir/img/img-00001-00088.nii $subj_dir/img/img-00001-00089.nii $subj_dir/img/img-00001-00090.nii $subj_dir/img/img-00001-00091.nii $subj_dir/img/img-00001-00092.nii $subj_dir/img/img-00001-00093.nii $subj_dir/img/img-00001-00094.nii $subj_dir/img/img-00001-00095.nii $subj_dir/img/img-00001-00096.nii $subj_dir/img/img-00001-00097.nii $subj_dir/img/img-00001-00098.nii $subj_dir/img/img-00001-00099.nii $subj_dir/img/img-00001-00100.nii $subj_dir/img/img-00001-00101.nii $subj_dir/img/img-00001-00102.nii $subj_dir/img/img-00001-00103.nii $subj_dir/img/img-00001-00104.nii $subj_dir/img/img-00001-00105.nii $subj_dir/img/img-00001-00106.nii $subj_dir/img/img-00001-00107.nii $subj_dir/img/img-00001-00108.nii $subj_dir/img/img-00001-00109.nii $subj_dir/img/img-00001-00110.nii $subj_dir/img/img-00001-00111.nii $subj_dir/img/img-00001-00112.nii $subj_dir/img/img-00001-00113.nii $subj_dir/img/img-00001-00114.nii $subj_dir/img/img-00001-00115.nii $subj_dir/img/img-00001-00116.nii $subj_dir/img/img-00001-00117.nii $subj_dir/img/img-00001-00118.nii $subj_dir/img/img-00001-00119.nii $subj_dir/img/img-00001-00120.nii $subj_dir/img/img-00001-00121.nii $subj_dir/img/img-00001-00122.nii $subj_dir/img/img-00001-00123.nii $subj_dir/img/img-00001-00124.nii $subj_dir/img/img-00001-00125.nii $subj_dir/img/img-00001-00126.nii $subj_dir/img/img-00001-00127.nii $subj_dir/img/img-00001-00128.nii $subj_dir/img/img-00001-00129.nii $subj_dir/img/img-00001-00130.nii $subj_dir/img/img-00001-00131.nii $subj_dir/img/img-00001-00132.nii $subj_dir/img/img-00001-00133.nii $subj_dir/img/img-00001-00134.nii $subj_dir/img/img-00001-00135.nii $subj_dir/img/img-00001-00136.nii $subj_dir/img/img-00001-00137.nii $subj_dir/img/img-00001-00138.nii $subj_dir/img/img-00001-00139.nii $subj_dir/img/img-00001-00140.nii $subj_dir/img/img-00001-00141.nii $subj_dir/img/img-00001-00142.nii $subj_dir/img/img-00001-00143.nii $subj_dir/img/img-00001-00144.nii $subj_dir/img/img-00001-00145.nii $subj_dir/img/img-00001-00146.nii $subj_dir/img/img-00001-00147.nii $subj_dir/img/img-00001-00148.nii $subj_dir/img/img-00001-00149.nii $subj_dir/img/img-00001-00150.nii $subj_dir/img/img-00001-00151.nii $subj_dir/img/img-00001-00152.nii $subj_dir/img/img-00001-00153.nii $subj_dir/img/img-00001-00154.nii $subj_dir/img/img-00001-00155.nii $subj_dir/img/img-00001-00156.nii $subj_dir/img/img-00001-00157.nii $subj_dir/img/img-00001-00158.nii $subj_dir/img/img-00001-00159.nii $subj_dir/img/img-00001-00160.nii $subj_dir/img/img-00001-00161.nii $subj_dir/img/img-00001-00162.nii $subj_dir/img/img-00001-00163.nii $subj_dir/img/img-00001-00164.nii $subj_dir/img/img-00001-00165.nii $subj_dir/img/img-00001-00166.nii $subj_dir/img/img-00001-00167.nii $subj_dir/img/img-00001-00168.nii $subj_dir/img/img-00001-00169.nii $subj_dir/img/img-00001-00170.nii $subj_dir/img/img-00001-00171.nii $subj_dir/img/img-00001-00172.nii $subj_dir/img/img-00001-00173.nii $subj_dir/img/img-00001-00174.nii $subj_dir/img/img-00001-00175.nii $subj_dir/img/img-00001-00176.nii $subj_dir/img/img-00001-00177.nii $subj_dir/img/img-00001-00178.nii $subj_dir/img/img-00001-00179.nii $subj_dir/img/img-00001-00180.nii $subj_dir/img/img-00001-00181.nii $subj_dir/img/img-00001-00182.nii $subj_dir/img/img-00001-00183.nii $subj_dir/img/img-00001-00184.nii $subj_dir/img/img-00001-00185.nii $subj_dir/img/img-00001-00186.nii $subj_dir/img/img-00001-00187.nii $subj_dir/img/img-00001-00188.nii $subj_dir/img/img-00001-00189.nii $subj_dir/img/img-00001-00190.nii $subj_dir/img/img-00001-00191.nii $subj_dir/img/img-00001-00192.nii $subj_dir/img/img-00001-00193.nii $subj_dir/img/img-00001-00194.nii $subj_dir/img/img-00001-00195.nii $subj_dir/img/img-00001-00196.nii $subj_dir/img/img-00001-00197.nii $subj_dir/img/img-00001-00198.nii $subj_dir/img/img-00001-00199.nii $subj_dir/img/img-00001-00200.nii $subj_dir/img/img-00001-00201.nii $subj_dir/img/img-00001-00202.nii $subj_dir/img/img-00001-00203.nii $subj_dir/img/img-00001-00204.nii $subj_dir/img/img-00001-00205.nii $subj_dir/img/img-00001-00206.nii $subj_dir/img/img-00001-00207.nii $subj_dir/img/img-00001-00208.nii $subj_dir/img/img-00001-00209.nii $subj_dir/img/img-00001-00210.nii $subj_dir/img/img-00001-00211.nii $subj_dir/img/img-00001-00212.nii $subj_dir/img/img-00001-00213.nii $subj_dir/img/img-00001-00214.nii $subj_dir/img/img-00001-00215.nii $subj_dir/img/img-00001-00216.nii $subj_dir/img/img-00001-00217.nii $subj_dir/img/img-00001-00218.nii $subj_dir/img/img-00001-00219.nii $subj_dir/img/img-00001-00220.nii $subj_dir/img/img-00001-00221.nii $subj_dir/img/img-00001-00222.nii $subj_dir/img/img-00001-00223.nii $subj_dir/img/img-00001-00224.nii $subj_dir/img/img-00001-00225.ni 1.2


    #echo "merging selfother run01 to 4d image"
    #fslmerge -tr /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01_bold /home/rt/R33rtsz/subjects/$subj/img/img-00003-*.nii 1.2
    fslnvols /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01_bold
    #echo "merging selfother run02 to 4d image"
    #fslmerge -tr /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-02_bold /home/rt/R33rtsz/subjects/$subj/img/img-00004-*.nii 1.2
    fslnvols /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-02_bold
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    echo "processing l1 selfother"
    bash level1_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer 0${run} V${version} 0${version_run_number} &
    #source level1_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer 02 V3 01 &
fi


if [ ${step} = process_stg_l2 ]
then
    if [ -f "/home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-02.feat/thresh_zstat2.nii" ]
    then
    echo "processing l2"
    source level2_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer
    else
    echo "l2 ready"
fi
fi

if [ ${step} = process_stg_cluster ]
then
read -p "Enter z-score to threshold largest cluster to ~100 voxels: "  stg_cluster_threshold
touch "/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_cluster_info.txt"
stg_clusterfile=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_cluster_info.txt
    fslmaths HarvardOxfordSTG_all.nii -mul /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/thresh_zstat1.nii /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii
    cluster -i /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii -t ${stg_cluster_threshold} -o /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_cluster_index --osize=/home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/cluster_size --mm> "${stg_clusterfile}"

 cat "${stg_clusterfile}" 
fi

if [ ${step} = process_stg_mask ]
then
read -p "Enter cluster number to create stg mask: "  stg_cluster_index
fslmaths -dt int /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_cluster_index -thr ${stg_cluster_index} -uthr ${stg_cluster_index} -bin /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_mni

cp /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_mni.nii /home/rt/R33rtsz/subjects/$subj/mask/mni/stg_mni.nii

flirt -in /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_anat_reg.gfeat/cope1.feat/stg_mni.nii -applyxfm -init /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/stg_mni -paddingsize 0.0 -interp nearestneighbour -ref /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii


fsleyes /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii -cm Gray /home/rt/R33rtsz/subjects/$subj/mask/mni/stg_mni.nii -cm Green
fi


if [ ${step} = process_rest ]
then
    echo "merging rest run01 to 4d image"
    #fslmerge -tr /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold /home/rt/R33rtsz/subjects/$subj/img/img-00001-*.nii 1.2
    fslnvols /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold
    echo "merging rest run02 to 4d image"
    #fslmerge -tr /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-02_bold /home/rt/R33rtsz/subjects/$subj/img/img-00002-*.nii 1.2
    fslnvols /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-02_bold
    echo "running melodic"
    source rsn_localizer.sh ${MURFI_SUBJECT_NAME} ses-localizer &
 
fi


if [ ${step} = process_rsn_mask ]
then
touch "/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt"
correlfile=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/Yeo_rsn_correl.txt

infile=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC.nii
flirt -in ${infile} -ref $FSLDIR/data/standard/MNI152_T1_2mm -applyxfm -mnisqform -out /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii
infile_2mm=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_2mm.nii

matfile=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.mat

examplefuncfile=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.ica/reg/example_func2standard.nii
            
yeo7networks=/home/rt/R33rtsz/scripts/FSL_7networks.nii

split_outfile=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/melodic_IC_

dmn_uthresh=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_uthresh.nii
cen_uthresh=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_uthresh.nii
smc_uthresh=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_uthresh.nii

dmn_thresh=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/dmn_mni_thresh
cen_thresh=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/cen_mni_thresh
smc_thresh=/home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-rest_run-01_bold.gica/groupmelodic.ica/smc_mni_thresh

fslcc --noabs -p 3 ${infile_2mm} ${yeo7networks} >>${correlfile}
fslsplit ${infile_2mm} ${split_outfile}

python get_rsn.py ${MURFI_SUBJECT_NAME}


#thresh=500
threshvalue=99.9
#while [$thresh>=100]
#do
#threshvalue=$(($threshvalue +0.01)) | bc
fslstats ${dmn_uthresh} -P $threshvalue >${dmn_thresh}
thresh="$(awk '{print $1}' ${dmn_thresh})"
fslmaths ${dmn_uthresh} -thr ${thresh} -bin ${dmn_thresh} -odt short

fslstats ${cen_uthresh} -P $threshvalue >${cen_thresh}
thresh="$(awk '{print $1}' ${cen_thresh})"
fslmaths ${cen_uthresh} -thr ${thresh} -bin ${cen_thresh} -odt short

fslstats ${smc_uthresh} -P $threshvalue >${smc_thresh}
thresh="$(awk '{print $1}' ${smc_thresh})"
fslmaths ${smc_uthresh} -thr ${thresh} -bin ${smc_thresh} -odt short

cp ${dmn_thresh} /home/rt/R33rtsz/subjects/$subj/mask/mni/dmn_mni.nii
cp ${cen_thresh} /home/rt/R33rtsz/subjects/$subj/mask/mni/cen_mni.nii
cp ${smc_thresh} /home/rt/R33rtsz/subjects/$subj/mask/mni/smc_mni.nii

flirt -in ${dmn_thresh} -applyxfm -init /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/dmn -paddingsize 0.0 -interp trilinear -ref /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii

flirt -in ${cen_thresh} -applyxfm -init /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/cen -paddingsize 0.0 -interp trilinear -ref /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii

flirt -in ${smc_thresh} -applyxfm -init /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/mask/smc -paddingsize 0.0 -interp trilinear -ref /home/rt/R33rtsz/subjects/${MURFI_SUBJECT_NAME}/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func.nii



gunzip /home/rt/R33rtsz/subjects/$subj/mask/dmn.nii
gunzip /home/rt/R33rtsz/subjects/$subj/mask/cen.nii
gunzip /home/rt/R33rtsz/subjects/$subj/mask/smc.nii


fsleyes /home/rt/R33rtsz/subjects/$subj/ses-localizer/func/${MURFI_SUBJECT_NAME}_ses-localizer_task-selfother_run-01.feat/example_func -cm gray /home/rt/R33rtsz/subjects/$subj/mask/dmn -cm blue /home/rt/R33rtsz/subjects/$subj/mask/cen -cm red /home/rt/R33rtsz/subjects/$subj/mask/smc -cm yellow /home/rt/R33rtsz/subjects/$subj/mask/stg -cm green
fi


