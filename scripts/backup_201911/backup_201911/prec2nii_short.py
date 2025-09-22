import nibabel as nb
import nypipe as np

for i in range(0,5):
    parFile='Dump-000'+str(i)+'.par'	
    img = nb.load(parFile)
    img2 = nb.Nifti1Image(img.get_data().astype(np.int16), img.affine, img.header)
    img2.set_data_dtype(np.int16)
    img2.header['scl_slope'] = 0
    img2.header['scl_inter'] = 0
    img2.to_filename('Dump-0000.nii')
