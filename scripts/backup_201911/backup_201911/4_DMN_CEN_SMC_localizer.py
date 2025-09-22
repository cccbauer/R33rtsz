#!/usr/bin/env python
# coding: utf-8

# In[1]:


import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from nipype.interfaces import fsl
from nipype.interfaces.fsl import MotionOutliers
#get_ipython().run_line_magic('matplotlib', 'inline')
import os.path
import subprocess
import os
from glob import glob


# In[2]:


subjID = ['R61rtsz537']
subjects = ["R61rtsz537"] 
sessions = ["ses-localizer"]
runs = ["run-01"]
data_path = ["/home/rt/rtsz/subjects/"]
script_path= ["/home/rt/rtsz/scripts/fsl_scripts/"]
fsfs_path= ["/home/rt/rtsz/subjects/"+str(subjects[0])+"/fsfs"]
subjID[0]


# # run MELODIC

# In[3]:


#check if already run
melodic_dir='%s%s/%s/func/%s_ses-localizer_task-rest_run-01.ica'%(data_path[0],subjects[0],sessions[0],subjects[0])
if os.path.exists(melodic_dir):
    print('melodic already run!')
else:
    for i in subjects:
        for j in sessions:
            for k in runs:
                os.system('bash %smelodic_localizer.sh %s %s %s %s %s' % (script_path[0],fsfs_path[0],data_path[0],i,j,k))
                print('running melodic %s %s %s' % (i,j,k))


# # get correls to Yeo 7networks

# In[4]:


for i in subjects:
    for j in sessions:
        for k in runs:
            infile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/filtered_func_data.ica/melodic_IC.nii.gz"]
            std_outfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/filtered_func_data.ica/melodic_IC_2mm.nii.gz"]
            matfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/reg/example_func2standard.mat"]
            examplefuncfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/reg/example_func.nii.gz"]
            
            yeo7networks=[script_path[0],"FSL_7networks.nii"]
            correlfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/filtered_func_data.ica/correl_file.txt"]
            split_outfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/filtered_func_data.ica/melodic_IC_"]
            dmnmaskfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/dmn.nii.gz"]
            cenmaskfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/cen.nii.gz"]
            smcmaskfile=[data_path[0],i,"/",j,"/func/",i,"_",j,"_task-rest_run-01.ica/smc.nii.gz"]

            infile = "".join(infile)
            std_outfile = "".join(std_outfile)
            matfile = "".join(matfile)
            yeo7networks = "".join(yeo7networks)
            correlfile = "".join(correlfile)
            split_outfile = "".join(split_outfile)
            dmnmaskfile = "".join(dmnmaskfile)
            cenmaskfile = "".join(cenmaskfile)
            smcmaskfile = "".join(smcmaskfile)
            examplefuncfile = "".join(examplefuncfile)
            file = open("%srun_melodic2std.sh" %(script_path[0]),"w")
            file.write("#!/bin/sh\n")
            file.write("flirt -in %s -applyxfm -init %s -out %s -paddingsize 0.0 -interp trilinear -ref %s\n" %(infile,matfile,std_outfile,yeo7networks))
            file.write("fslcc --noabs -p 3 %s %s >%s\n" %(std_outfile,yeo7networks,correlfile))
            file.write("fslsplit %s %s\n" %(infile,split_outfile))

            file.close()
            #!cat run_melodic2std.sh
            os.system('sbatch --time=0-01:00:00 --qos=gablab %srun_melodic2std.sh' %(script_path[0]))
            #print(mo.cmdline)
        


# # get DMN, CEN, SMC

# In[6]:


import pandas as pd
from nipype.interfaces.fsl import ImageStats
fslcc_info = pd.read_table(correlfile, sep=' ', skipinitialspace=True, header=None)
#list(fslcc_info)
fslcc_info.sort_values(by=[1, 2], ascending=False, inplace=True)
dmn_info = fslcc_info.ix[fslcc_info[1] == 7, :].values
cen_info = fslcc_info.ix[fslcc_info[1] == 6, :].values
smc_info = fslcc_info.ix[fslcc_info[1] == 2, :].values

roi1 = int(dmn_info[0, 0]-1)
roi2  = int(cen_info[0, 0]-1)
roi3  = int(smc_info[0, 0]-1)

dmnfuncfile=split_outfile+'%0.4d.nii.gz' % roi1
cenfuncfile=split_outfile+'%0.4d.nii.gz' % roi2
smcfuncfile=split_outfile+'%0.4d.nii.gz' % roi3


censtats = ImageStats(in_file=cenfuncfile, op_string = '-P 99')
cenres = censtats.run()
CENzthresh = float(str(cenres.outputs)[-9:])

dmnstats = ImageStats(in_file=dmnfuncfile, op_string = '-P 99')
dmnres = dmnstats.run()
DMNzthresh = float(str(dmnres.outputs)[-9:])

smcstats = ImageStats(in_file=smcfuncfile, op_string = '-P 99')
smcres = smcstats.run()
SMCzthresh = float(str(smcres.outputs)[-9:])



#print() 'roi 1 is %s, z threshold is'%os.path.join(resting_state_dir,'..','rs_localizer','ica','stats',zstats[int(roi1)-1]), CENzthresh
#print 'roi 2 is %s, z threshold is'%os.path.join(resting_state_dir,'..','rs_localizer','ica','stats',zstats[int(roi2)-1]), DMNzthresh
#print 'roi 3 is %s, z threshold is'%os.path.join(resting_state_dir,'..','rs_localizer','ica','stats',zstats[int(roi3)-1]), SMCzthresh

#print 'roi 3 is %s'%os.path.join(resting_state_dir,'..','rs_localizer','ica','stats',zstats[int(roi3)-1])

#binarize the roi components
""""mask_by_grey = False
if mask_by_grey:
    os.system('fslmaths %s -thr %s -bin %s -odt short'% dmnfuncfile,
                                                       CENzthresh,
                                                       os.path.join(resting_state_dir,'..','segment2vol','fast', 'brain_seg_0.nii'),
                                                       os.path.join(resting_state_dir,'..','mask','cen.nii')))
    os.system('fslmaths %s -thr %s -mul %s -bin %s -odt short'%(os.path.join(resting_state_dir,'..','rs_localizer','ica','stats', zstats[int(roi2)-1]),
                                                       DMNzthresh,
                                                       os.path.join(resting_state_dir,'..','segment2vol','fast', 'brain_seg_0.nii'),
                                                       os.path.join(resting_state_dir,'..','mask','dmn.nii')))   
    
    
#make smc_rhand from pmc_lh and smc_lhand from pmc_rhemisphere
    os.system('fslmaths %s -thr %s -mul %s -mul %s -bin %s -odt short'%(os.path.join(resting_state_dir,'..','rs_localizer','ica','stats', zstats[int(roi3)-1]),
                                                       SMCzthresh,
                                                       os.path.join(resting_state_dir,'..','segment2vol','fast', 'brain_seg_0.nii'),
                                                       os.path.join(resting_state_dir,'..','..','..','masks','pmc_rHemisphere.nii'),
                                                       os.path.join(resting_state_dir,'..','mask','smc_lh.nii')))
    
    os.system('fslmaths %s -thr %s -mul %s -mul %s -bin %s -odt short'%(os.path.join(resting_state_dir,'..','rs_localizer','ica','stats', zstats[int(roi3)-1]),
                                                       SMCzthresh,
                                                       os.path.join(resting_state_dir,'..','segment2vol','fast', 'brain_seg_0.nii'),
                                                       os.path.join(resting_state_dir,'..','..','..','masks','pmc_lHemisphere.nii'),
                                                       os.path.join(resting_state_dir,'..','mask','smc_rh.nii')))  
else:"""

os.system('fslmaths %s -thr %10.6f -bin %s -odt short' % (dmnfuncfile, DMNzthresh,dmnmaskfile))
os.system('fslmaths %s -thr %10.6f -bin %s -odt short' % (cenfuncfile, CENzthresh,cenmaskfile))
os.system('fslmaths %s -thr %10.6f -bin %s -odt short' % (smcfuncfile, SMCzthresh,smcmaskfile))


#os.system('echo cp %s %s'%(os.path.join(resting_state_dir,'..','mask','smc_lh.nii', ),#
#                           os.path.join(sham_dir,'mask/' )))
#os.system('echo cp %s %s'%(os.path.join(resting_state_dir,'..','mask','smc_rh.nii', ),
#                           os.path.join(sham_dir,'mask/' )))"""


# # Inspect DMN/CEN/SMC masks

# In[7]:


os.system('fslview %s %s -l Blue %s -l Red %s -l Green' % (examplefuncfile,dmnmaskfile,cenmaskfile,smcmaskfile))


# # Copy to masks folder

# In[8]:


masks_dir='%s%s/%s/masks/'%(data_path[0],subjects[0],sessions[0])
if not os.path.exists(masks_dir):
    os.makedirs(masks_dir)
os.system('cp %s %s'% (dmnmaskfile,masks_dir))
os.system('cp %s %s'% (cenmaskfile,masks_dir))
os.system('cp %s %s'% (smcmaskfile,masks_dir))


# In[ ]:




