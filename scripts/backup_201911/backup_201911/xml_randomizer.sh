#!/bin/bash

#this script copies the original xml files and gives them the subject randomized order.
subject=$1
run1=$2
run2=$3
run3=$4
run4=$5
run5=$6
run6=$7
run7=$8
run8=$9
run9=$10
run10=$11


usage="usage: $(basename $0) subject <order_of_randomized_runs> [2 5 7 ...]"

# Check for the required arguments.
if [ -z "$subject" ]; then
  echo "$(tput setaf 1)ERROR: subject ID must be provided.$(tput sgr0)"
  echo "$usage"
  exit 1
fi

# Check for the required arguments.
if [ -z "$run01" ]; then
  echo "$(tput setaf 1)ERROR: randomized run numbers are missing.$(tput sgr0)"
  echo "$usage"
  exit 1
fi


for run_no in {1..10};do
cp /home/rt/rtsz/subjects/${subject}/xml/xml_orig/${subject}_run${run_no}.xml /home/rt/rtsz/subjects/${subject}/xml/${subject}_run${run_no}.xml
done

