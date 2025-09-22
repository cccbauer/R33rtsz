#!/usr/bin/env python
import os
import sys



def register_images(subject_dir, mean, rois, matrix):
    target = os.path.join(subject_dir, 'xfm', 'study_ref.nii')
    if not os.path.exists(target):
        raise IOError('Target: %s does not exist' % target)
    target_strip = 'target_brain'
    mean_strip = 'mean_brain'
    cmd = 'bet {target} {target_strip}'.format(target=target, target_strip=target_strip)
    os.system(cmd)
    cmd = 'bet {mean} {mean_strip}'.format(mean=mean, mean_strip=mean_strip)
    os.system(cmd)
    out = 'mean2ref'
    matrix = matrix
    cmd = ('flirt -in {mean_strip} -ref {target_strip} -o {out} -omat {matrix} -dof 6 '
           '-searchrx -180 180 -searchry -180 180 -searchrz -180 180').format(mean_strip=mean_strip,
                                                                              target_strip=target_strip,
                                                                              out=out,
                                                                              matrix=matrix)
    os.system(cmd)
    for roi in rois:
        path, roi_name = os.path.split(roi)
        out_roi = os.path.join(subject_dir, 'mask', roi_name)
        cmd = ('flirt -in {roi} -ref {target_strip} -o {out_roi} -init {matrix} '
               '-applyxfm -interp nearestneighbour -datatype short').format(roi=roi,
                                                                            target_strip=target_strip,
                                                                            out_roi=out_roi,
                                                                            matrix=matrix)
        os.system(cmd)

if __name__ == "__main__":
    import argparse
    defstr = ' (default %(default)s)'
    parser = argparse.ArgumentParser(prog='register2mean.py',
                                     description=__doc__)
    parser.add_argument('-s', '--subject_dir', dest='subject_dir', required=True,
                        help='murfi subject dir')
    parser.add_argument('-r', '--rois', default=[], required=True,
                        nargs='+', type=str,
                        help="Binary ROIregion masks")
    parser.add_argument('-m', '--mean', dest="mean", required=True,
                        help="Mean image")
    parser.add_argument('-mat', '--matrix', dest="matrix", required=True,
                        help="Mean image")
    args = parser.parse_args()
    register_images(args.subject_dir, args.mean, args.rois, args.matrix)
