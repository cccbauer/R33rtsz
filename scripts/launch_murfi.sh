#!/bin/sh

export FSLOUTPUTTYPE=NIFTI_GZ # added by JZ 11/19/2024

if [[ -z $MURFI_SUBJECT_NAME ]];
then
    # Initial setup - get participant ID and step
    input_string=$(zenity --forms --title="MURFI R33 GUI" \
    --separator=" " \
    --add-entry="Participant ID (sub-R33rtsz###)" \
    --add-combo="Step" --combo-values "create|setup" \
    --cancel-label "Exit" --ok-label "Run Selected Step")
    ret=$?

    # Parse zenity output using space as delimiter
    read -a input_array <<< "$input_string"
    participant_id=${input_array[0]}
    step=${input_array[1]}
    
    # Ensure proper participant ID format
    if [[ ! $participant_id =~ ^sub-R33rtsz[0-9]+$ ]]; then
        if [[ $participant_id =~ ^[0-9]+$ ]]; then
            participant_id="sub-R33rtsz${participant_id}"
        else
            zenity --error --text="Invalid participant ID format. Use: sub-R33rtszXXX or just the number"
            exit 1
        fi
    fi
    
else
    # Subsequent runs - participant already set
    input_string=$(zenity --forms --title="MURFI R33 GUI" \
    --text="PARTICIPANT NAME: ${MURFI_SUBJECT_NAME}" \
    --separator=" " \
    --add-combo="Step" --combo-values "setup|2vol|register|resting|get_rs_networks|process_rest_masks|feedback|generic_feedback|dmn|smc|cleanup" \
    --add-combo="Session (if applicable)" --combo-values "|ses-localizer|ses-real|ses-sham" \
    --add-entry="Run number (1-4, if applicable)" \
    --cancel-label "Exit" --ok-label="Run Selected Step")
    ret=$?
    
    # Parse zenity output
    read -a input_array <<< "$input_string"
    step=${input_array[0]}
    ses=${input_array[1]}
    run=${input_array[2]}
    participant_id=$MURFI_SUBJECT_NAME
fi

# If user selects the Exit button, then quit MURFI
if [[ $ret == 1 ]];
then
    exit 0
fi

# Validate inputs based on step
case ${step} in
    "feedback")
        if [[ -z $ses || -z $run ]]; then
            zenity --error --text="Feedback step requires both session and run number"
            bash launch_murfi.sh
            exit 1
        fi
        ;;
    "generic_feedback"|"dmn"|"smc")
        if [[ -z $run ]]; then
            zenity --error --text="This step requires a run number"
            bash launch_murfi.sh
            exit 1
        fi
        ;;
    "get_rs_networks"|"process_rest_masks")
        if [[ -z $ses || -z $run ]]; then
            zenity --error --text="This step requires both session and run number"
            bash launch_murfi.sh
            exit 1
        fi
        ;;
esac

# Log the command
log_dir="/home/rt/R33rtsz/subjects/${participant_id}"
if [[ ! -d "$log_dir" ]]; then
    mkdir -p "$log_dir"
fi

# Run selected step
case ${step} in
    "create"|"setup")
        echo "[$(date +%F_%T)] source createxml.sh ${participant_id} ${step}" >> "${log_dir}/murfi_command_log.txt"
        clear
        source createxml.sh ${participant_id} ${step}
        ;;
    "2vol"|"register"|"resting"|"cleanup")
        echo "[$(date +%F_%T)] source feedback.sh ${participant_id} ${step}" >> "${log_dir}/murfi_command_log.txt"
        clear
        source feedback.sh ${participant_id} ${step}
        ;;
    "get_rs_networks")
        echo "[$(date +%F_%T)] source feedback.sh ${participant_id} ${step} ${ses} ${run}" >> "${log_dir}/murfi_command_log.txt"
        clear
        source feedback.sh ${participant_id} ${step} ${ses} ${run}
        ;;
    "process_rest_masks")
        echo "[$(date +%F_%T)] source feedback.sh ${participant_id} process_rest_masks ${ses} ${run}" >> "${log_dir}/murfi_command_log.txt"
        clear
        source feedback.sh ${participant_id} process_rest_masks ${ses} ${run}
        ;;
    "feedback")
        # For feedback, construct the proper session task name
        task_name="${ses}_task-feedback"
        echo "[$(date +%F_%T)] source feedback.sh ${participant_id} ${step} ${task_name} ${run}" >> "${log_dir}/murfi_command_log.txt"
        clear
        source feedback.sh ${participant_id} ${step} ${task_name} ${run}
        ;;
    "generic_feedback"|"dmn"|"smc")
        echo "[$(date +%F_%T)] source feedback.sh ${participant_id} ${step} ${ses} ${run}" >> "${log_dir}/murfi_command_log.txt"
        clear
        source feedback.sh ${participant_id} ${step} ${ses} ${run}
        ;;
    *)
        zenity --error --text="Unknown step: ${step}"
        ;;
esac

# Re-launch script to keep MURFI GUI open 
bash launch_murfi.sh
