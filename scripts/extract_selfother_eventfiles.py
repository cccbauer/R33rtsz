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
import csv

# In[2]:



subjID = sys.argv[1]
session = sys.argv[2]
os.system('clear')
subject_data_dir="/home/rt/R33rtsz/subjects/%s/%s/func/" %(subjID,session)
output_dir="/home/rt/R33rtsz/subjects/%s/%s/func/" %(subjID,session)

tsv1="%s%s_%s_task-selfother_run-01_events.tsv" %(subject_data_dir,subjID,session)
#print(tsv1)
tsv2="%s%s_%s_task-selfother_run-02_events.tsv" %(subject_data_dir,subjID,session)
#print(tsv1)
df1 = pd.read_csv("%s%s_%s_task-selfother_run-01_events.tsv" %(subject_data_dir,subjID,session), sep="\t", engine='python')
df2 = pd.read_csv("%s%s_%s_task-selfother_run-02_events.tsv" %(subject_data_dir,subjID,session), sep="\t", engine='python')

#print(df1)
#print(df2)

#check that behavioral data is available and complete
print('##########################################')
print('+ checking if behavioral data is complete')
while True:
    if len(df1.index)==97 and len(df2.index)==97:
        print('+ files OK')

		# filtering the rows where block_type contains baseline, self or other
		#run-01
        for x in df1.itertuples():
            if x[5].find('baseline') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-01_baseline_events.tsv" %(output_dir,subjID,session), "a"))
            elif x[5].find('self') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-01_self_events.tsv" %(output_dir,subjID,session), "a"))
            elif x[5].find('other') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-01_other_events.tsv" %(output_dir,subjID,session), "a"))
            elif x[5].find('question') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-01_question_events.tsv" %(output_dir,subjID,session), "a"))
		#run-02

        for x in df2.itertuples():
            if x[5].find('baseline') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-02_baseline_events.tsv" %(output_dir,subjID,session), "a"))
            elif x[5].find('self') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-02_self_events.tsv" %(output_dir,subjID,session), "a"))
            elif x[5].find('other') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-02_other_events.tsv" %(output_dir,subjID,session), "a"))
            elif x[5].find('question') != -1:
                print(x[1],x[2],1,file=open("%s%s_%s_task-selfother_run-02_question_events.tsv" %(output_dir,subjID,session), "a"))

                print("+ evs created OK")
                print('##########################################')
                break
        break

    else:
        print('##########################################')
        print('+ file not found or inclomplete, please check:')
        print(tsv1)
        print(tsv2)
        break

	
	
 












