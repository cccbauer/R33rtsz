#! /bin/bash

input=$1

fslmaths ${input}_mni.nii ${input} -odt short
