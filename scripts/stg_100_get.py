#!/usr/bin/env python
# coding: utf-8

# In[1]:


import pandas as pd
from nipype.interfaces.fsl import ImageStats
import numpy as np
import matplotlib.pyplot as plt
from nipype.interfaces import fsl
from nipype.interfaces.fsl import MotionOutliers
#get_ipython().run_line_magic('matplotlib', 'inline')
import os.path
import subprocess
import os
from glob import glob
import sys

# In[2]:



subjID = sys.argv[1]
ROIsize = sys.argv[2]

subject_data_dir="/home/rt/rtsz/data/sub-%s/ses-localizer/func/" %(subjID)
subj_dir="/home/rt/rtsz/subjects/%s/" %(subjID)

# # get stg cluster with ~100 voxel size
os.system('touch %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_info.txt' %(subject_data_dir,subjID))
    
stg_clusterfile=('%ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_info.txt' %(subject_data_dir,subjID))

os.system('fslmaths HarvardOxfordSTG_all.nii.gz -mul %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/thresh_zstat1.nii.gz %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii.gz' %(subject_data_dir,subjID,subject_data_dir,subjID))


stg_cluster_threshold=2
os.system('cluster -i %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii.gz -t 2 -o %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index --osize=%ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/cluster_size --mm> %s'%(subject_data_dir,subjID,subject_data_dir,subjID,subject_data_dir,subjID,stg_clusterfile))

stg_clusterfile_read = pd.read_csv(stg_clusterfile, sep='\t', skipinitialspace=True)
list(stg_clusterfile_read)
stg_cluster_ix =stg_clusterfile_read.iloc[0,0]
stg_cluster_size =stg_clusterfile_read.iloc[0,1]


#this value you can change to modify mask size
try:
  while stg_cluster_size>=int(ROIsize):
    stg_cluster_threshold = stg_cluster_threshold + .1
    #print(stg_cluster_threshold)
    os.system('cluster -i %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/HO_stg_masked_thresh_zstat1.nii.gz -t %d -o %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index --osize=%ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/cluster_size --mm> %s'%(subject_data_dir,subjID,stg_cluster_threshold,subject_data_dir,subjID,subject_data_dir,subjID,stg_clusterfile))
    stg_clusterfile_read = pd.read_csv(stg_clusterfile, sep='\t', skipinitialspace=True)
    #list(stg_clusterfile_read)
    stg_cluster_ix =stg_clusterfile_read.iloc[0,0]
    stg_cluster_size =stg_clusterfile_read.iloc[0,1]
    #print(stg_cluster_ix,stg_cluster_size)
#os.system('cat %s' %(stg_clusterfile)) 
except StopIteration:   
  pass

os.system('fslmaths -dt int %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_cluster_index -thr %d -uthr %d -bin %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni' %(subject_data_dir,subjID,stg_cluster_ix,stg_cluster_ix,subject_data_dir,subjID))

os.system('fslmaths /home/rt/rtsz/scripts/MNI152_T1_2mm_brain_mask.nii.gz -mul %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni' %(subject_data_dir,subjID,subject_data_dir,subjID))

os.system('cp %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni.nii.gz %smask/mni/stg_mni.nii.gz'  %(subject_data_dir,subjID,subj_dir))

print('STG ROI voxels: ',stg_cluster_size)

#os.system('flirt -in %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_mni.nii.gz -applyxfm -init %ssub-%s_ses-localizer_task-selfother_run-01.feat/reg/standard2example_func.mat -out %ssub-%s_ses-localizer_task-selfother.gfeat/cope1.feat/stg_example_func -paddingsize 0.0 -interp nearestneighbour -ref %ssub-%s_ses-localizer_task-selfother_run-01.feat/example_func.nii.gz' %(subject_data_dir,subjID,subject_data_dir,subjID,subject_data_dir,subjID,subject_data_dir,subjID))











