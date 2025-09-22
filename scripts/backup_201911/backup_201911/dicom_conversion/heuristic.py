"""Heuristic to convert dicoms to nifti in Brain Imaging Data Structure format
for the R61 realtime schizophrenia project.

Use this heuristic with [heudiconv](https://github.com/nipy/heudiconv).


Scanning paradigm
-----------------

    - Day 1: localizer
    - Day 2: real or sham feedback
    - Day 3: real or enhanced

Session names
-------------

    - `localizer`: day 1
    - `real`: real feedback, can either be day 2 or day 3.
    - `sham`: sham feedback, always day 2 and only for some participants.
    - `enhanced`: always day 3 of participants randomized to real

Notes
-----
    - localizer analyzed all together.
    - listen/selfref for day 2 real and day 3 real analyzed together.
    - day 3 rtDMN enhanced.
    - sham analyzed all together on its own. not everyone gets a sham.

"""


def create_key(template, outtype=('nii.gz',), annotation_classes=None):
    if template is None or not template:
        raise ValueError('Template must be a valid format string')
    return (template, outtype, annotation_classes)


def infotodict(seqinfo):
    """Heuristic evaluator for determining which runs belong where

    allowed template fields - follow python string module:

    item: index within category
    subject: participant id
    seqitem: run number during scanning
    subindex: sub index within group
    """

    t1 = create_key('sub-{subject}/{session}/anat/sub-{subject}_{session}_T1w')
    t2 = create_key('sub-{subject}/{session}/anat/sub-{subject}_{session}_T2w')

    # TODO(kaczmarj): if BEP is approved, change `acq` to `dir` where relevant.
    rest = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-rest_run-{item:02d}_bold')

    fmap = create_key(
        'sub-{subject}/{session}/fmap/sub-{subject}_{session}_run-{item:02d}_dir-{dir}')

    selfother = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-selfother_run-{item:02d}_bold')
    selfref = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-selfref_run-{item:02d}_bold')
    motor = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-motor_run-{item:02d}_bold')

    # Real feedback and sham feedback functional tasks.
    nofeedback_STG = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-nofeedback_run-{item:02d}_bold')
    feedback_STG = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-feedback_run-{item:02d}_bold')

    nofeedback_DMN = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-DMNnofeedback_run-{item:02d}_bold')
    feedback_DMN = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-DMNfeedback_run-{item:02d}_bold')

    dwi = create_key(
        'sub-{subject}/{session}/dwi/sub-{subject}_{session}_acq-{dir}_dwi')

    info = {
        t1: [],
        t2: [],
        rest: [],
        fmap: [],
        dwi: [],
        selfother: [],
        selfref: [],
        motor: [],
        nofeedback_STG: [],
        feedback_STG: [],
        nofeedback_DMN: [],
        feedback_DMN: [],
    }

    for s in seqinfo:

        # T1.
        if (s.dim1, s.dim2, s.dim3, s.dim4) == (256, 256, 176, 1) and 'T1w' in s.protocol_name and not s.is_motion_corrected:
            info[t1] = [s.series_id]

        # T2.
        elif s.dim3 == 176 and s.dim4 == 1 and 'T2w' in s.protocol_name and not s.is_motion_corrected:
            info[t2].append(s.series_id)

        # Resting state (AP and PA).
        elif s.dim4 > 100 and 'task-rest' in s.protocol_name and not s.is_motion_corrected:
            info[rest].append(s.series_id)
            #uncoment this if you want to include direction else run-01 is PA and run-02 ia AP
         #if s.protocol_name.endswith('AP'):
              #  info[resting_state].append({'item': s.series_id, 'dir': 'ap'})
            #elif s.protocol_name.endswith('PA'):
             #   info[resting_state].append({'item': s.series_id, 'dir': 'pa'})

        # fmap (AP and PA).
        elif (s.dim1, s.dim2, s.dim3, s.dim4) == (128, 128, 68, 3) and 'fmap' in s.protocol_name:
            if 'AP' in s.protocol_name:
                info[fmap].append({'item': s.series_id, 'dir': 'ap'})
            elif 'PA' in s.protocol_name:
                info[fmap].append({'item': s.series_id, 'dir': 'pa'})

        # fMRI selfother task.
        elif s.dim4 == 222  and 'task-selfother' in s.protocol_name:
            info[selfother].append(s.series_id)
   #uncoment this if you want to include direction else run-01 is PA and run-02 ia AP
         #if s.protocol_name.endswith('AP'):
              #  info[resting_state].append({'item': s.series_id, 'dir': 'ap'})
            #elif s.protocol_name.endswith('PA'):
             #   info[resting_state].append({'item': s.series_id, 'dir': 'pa'})

        # fMRI self reference task.
        elif s.dim4 == 250 and 'task-selfref' in s.protocol_name:
            info[selfref].append(s.series_id)
   #uncoment this if you want to include direction else run-01 is PA and run-02 ia AP
         #if s.protocol_name.endswith('AP'):
              #  info[resting_state].append({'item': s.series_id, 'dir': 'ap'})
            #elif s.protocol_name.endswith('PA'):
             #   info[resting_state].append({'item': s.series_id, 'dir': 'pa'})

        # fMRI motor task. Only in localizer session.
        elif s.dim4 == 100 and 'task-motor' in s.protocol_name and not s.is_motion_corrected:
            info[motor].append(s.series_id)

        # STG, SMC or DMN feedback tasks.
        # QUESTION(kaczmarj): what should the cutoff for timeseries be? Normal is 96.
        elif s.dim4 > 80 and 'task-nofeedback' in s.protocol_name:
            info[nofeedback_STG].append(s.series_id)
        elif s.dim4 > 80 and 'task-feedback' in s.protocol_name :
            info[feedback_STG].append(s.series_id)
        elif s.dim4 > 80 and 'task-DMNnofeedback' in s.protocol_name:
            info[nofeedback_DMN].append(s.series_id)
        elif s.dim4 > 80 and 'task-DMNfeedback' in s.protocol_name:
            info[feedback_DMN].append(s.series_id)

        # Diffusion (AP and PA).
        elif (s.dim1, s.dim2, s.dim3, s.dim4) == (140, 140, 92, 100) and 'dwi' in s.protocol_name:
            if 'AP' in s.protocol_name:
                info[dwi].append({'item': s.series_id, 'dir': 'ap'})
            elif 'PA' in s.protocol_name:
                info[dwi].append({'item': s.series_id, 'dir': 'pa'})

    return info
