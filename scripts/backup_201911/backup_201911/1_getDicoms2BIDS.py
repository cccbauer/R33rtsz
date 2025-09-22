#!/usr/bin/env python
# coding: utf-8

# In[1]:


import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from nipype.interfaces import fsl
from nipype.interfaces.fsl import MotionOutliers
get_ipython().run_line_magic('matplotlib', 'inline')
import os.path
import subprocess
import shutil


# In[2]:


subjID = ['R61rtsz531']
subjects = ["sub-R61rtsz531"] 
sessions = ["ses-localizer"]
runs = ["run-01","run-02"]
data_path = ["/om4/group/gablab/data/R61rtsz/"]
#data_path1 = ["/om4/group/gablab/data/R61rtsz/"]
dicom_path = ["/om4/group/gablab/data/R61rtsz/dicoms/"]
subjID[0]


# # Fetch dicoms

# In[3]:


dicom_loc = subprocess.Popen(["SessionFinder --s %s" %(subjID[0])], stdout=subprocess.PIPE, shell=True)
(dicom_loc_out, dicom_loc_err) = dicom_loc.communicate()
#print("dicom_loc:", out)
dicom_loc_find= "/mindhive/MRI/Prisma_fit"
dicom_begin=dicom_loc_out.find(dicom_loc_find)
dicoms_orig=dicom_loc_out[dicom_begin:len(dicom_loc_out)-1]
#print(dicoms_orig)
dicoms_localizer = dicom_path[0]+subjID[0]+'/localizer/'
#print(dicoms_localizer)
print("copying dicoms of %s, this may take about 10min." %(subjID[0]))
shutil.copytree(dicoms_orig, dicoms_localizer)


# # Convert dicoms to BIDS

# In[4]:


os.system('sbatch --qos=gablab --array=0 /om4/group/gablab/data/R61rtsz/scripts/dicom_conversion/convert.sh /om4/group/gablab/data/R61rtsz/dicoms localizer %s' %(subjID[0]))
print("converting dicoms of %s, this may take about 60min." %(subjID[0]))


# # ready to run localizers, scripts 2, 3 & 4

# In[ ]:




