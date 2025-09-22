#! /bin/bash

label=$1

singularity run --cleanenv /home/rt/singularity-images/fmriprep-3.0.3.simg \
    /home/rt/rtsz/data/fmriprepTest /home/rt/rtsz/data/preprocessed \
   participant \
    --participant-label ${label}
