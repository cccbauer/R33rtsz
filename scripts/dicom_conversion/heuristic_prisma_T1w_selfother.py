"""Heuristic to convert dicoms to nifti in Brain Imaging Data Structure format
for the R61 realtime schizophrenia project.

Use this heuristic with [heudiconv](https://github.com/nipy/heudiconv).


Scanning paradigm
-----------------

    - Day 1: localizer
    - Day 2: real or sham feedback
    - Day 3: participants who got real feedback on day 2 get no feedback, and
        participants who got sham feedback get real feedback.

Session names
-------------

    - `localizer`: day 1
    - `real`: real feedback, can either be day 2 or day 3.
    - `sham`: sham feedback, always day 2 and only for some participants.
    - `nofeedback`: no feedback, always day 3, and only for participants who
        got real feedback on day 2.

Notes
-----
    - localizer analyzed all together.
    - listen/selfref for day 2 real and day 3 real analyzed together.
    - day 3 no feedback to measure how long neurofeedback lasts.
    - sham analyzed all together on its own. not everyone gets a sham.

Tasks
-----
    - ? listen, selfref, feedback, nofeedback1, nofeedback2

TODO spin echo corresponds to rest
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
    resting_state = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-rest_acq-{dir}_bold')

    epi = create_key(
        'sub-{subject}/{session}/fmap/sub-{subject}_{session}_dir-{dir}_epi')

    selfother = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-selfother_run-{item:02d}_bold')
    selfref = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-selfref_run-{item:02d}_bold')
    motor = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-motor_run-{item:02d}_bold')

    # Real feedback and sham feedback functional tasks.
    nofb1 = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-nofb1_run-{item:02d}_bold')
    fb1 = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-fb1_run-{item:02d}_bold')
    fb2 = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-fb2_run-{item:02d}_bold')
    fb3 = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-fb3_run-{item:02d}_bold')
    fb4 = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-fb4_run-{item:02d}_bold')
    nofb2 = create_key(
        'sub-{subject}/{session}/func/sub-{subject}_{session}_task-nofb2_run-{item:02d}_bold')

    dwi = create_key(
        'sub-{subject}/{session}/dwi/sub-{subject}_{session}_acq-{dir}_dwi')

    info = {
        t1: [],
        t2: [],
        resting_state: [],
        epi: [],
        dwi: [],
        selfother: [],
        selfref: [],
        motor: [],
        nofb1: [],
        fb1: [],
        fb2: [],
        fb3: [],
        fb4: [],
        nofb2: [],
    }

    for s in seqinfo:

        # T1.
        if (s.dim1, s.dim2, s.dim3, s.dim4) == (256, 256, 176, 1) and 'T1w' in s.protocol_name and not s.is_motion_corrected:
            info[t1] = [s.series_id]

        # T2.
        elif s.dim3 == 176 and s.dim4 == 1 and 'T2w' in s.protocol_name and not s.is_motion_corrected:
            info[t2].append(s.series_id)

        # Resting state (AP and PA).
        elif (s.dim1, s.dim2, s.dim3, s.dim4) == (108, 108, 65, 300) and 'task-rest' in s.protocol_name and not s.is_motion_corrected:
            if s.protocol_name.endswith('AP'):
                info[resting_state].append({'item': s.series_id, 'dir': 'ap'})
            elif s.protocol_name.endswith('PA'):
                info[resting_state].append({'item': s.series_id, 'dir': 'pa'})

        # EPI (AP and PA).
        elif (s.dim1, s.dim2, s.dim3, s.dim4) == (108, 108, 260, 1) and 'fmap' in s.protocol_name and not s.is_motion_corrected:
            if s.protocol_name.endswith('AP'):
                info[epi].append({'item': s.series_id, 'dir': 'ap'})
            elif s.protocol_name.endswith('PA'):
                info[epi].append({'item': s.series_id, 'dir': 'pa'})

        # fMRI self other (listening) task.
        elif s.dim4 > 100 and 'task-selfother' in s.protocol_name and not s.is_motion_corrected:
            #info[selfother].append(s.series_id):
            if s.protocol_name.endswith('AP'):
                info[epi].append({'item': s.series_id, 'dir': 'ap'})
            elif s.protocol_name.endswith('PA'):
                info[epi].append({'item': s.series_id, 'dir': 'pa'})

        # fMRI self reference task.
        elif s.dim4 > 100 and 'task-selfref' in s.protocol_name and not s.is_motion_corrected:
            info[selfref].append(s.series_id)

        # fMRI motor task. Only in localizer session.
        elif s.dim4 > 50 and 'task-motor' in s.protocol_name and not s.is_motion_corrected:
            info[motor].append(s.series_id)

        # Real feedback tasks.
        # QUESTION(kaczmarj): what should the cutoff for timeseries be? Normal is 96.
        elif s.dim4 > 80 and 'nofb1' in s.protocol_name and not s.is_motion_corrected:
            info[nofb1].append(s.series_id)
        elif s.dim4 > 80 and 'fb1' in s.protocol_name and not s.is_motion_corrected:
            info[fb1].append(s.series_id)
        elif s.dim4 > 80 and 'fb2' in s.protocol_name and not s.is_motion_corrected:
            info[fb2].append(s.series_id)
        elif s.dim4 > 80 and 'fb3' in s.protocol_name and not s.is_motion_corrected:
            info[fb3].append(s.series_id)
        elif s.dim4 > 80 and 'fb4' in s.protocol_name and not s.is_motion_corrected:
            info[fb4].append(s.series_id)
        elif s.dim4 > 80 and 'nofb2' in s.protocol_name and not s.is_motion_corrected:
            info[nofb2].append(s.series_id)

        # Diffusion (AP and PA).
        elif (s.dim1, s.dim2, s.dim3, s.dim4) == (120, 120, 66, 72) and 'dwi' in s.protocol_name and not s.is_motion_corrected:
            if s.protocol_name.endswith('AP'):
                info[dwi].append({'item': s.series_id, 'dir': 'ap'})
            elif s.protocol_name.endswith('PA'):
                info[dwi].append({'item': s.series_id, 'dir': 'pa'})

    return info
