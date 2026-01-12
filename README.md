# MRtrix3 container with third-party dependencies

This repository contains the requisite information to build a Docker container
that encapsulates not only the *MRtrix3* software,
but also several commands from third-party neuroimaging software packages
that are utilised by at least one *MRtrix3* Python script.
This container does not include comprehensive installations of those third-party softwares;
instead, to minimise container size
(and to avoid redistribution of others' software packages under a different name),
it contains only those components of those third party softwares
that are utilised by at least one of the Python scripts that is bundled with *MRtrix3*.

## Building the container

The following external dependencies are not automatically downloaded by the Docker build process,
and must be explicitly downloaded and placed in the working directory.

-   The ART ACPCDetect tool

    This cannot be downloaded directly via e.g. `wget`,
    as it requires logging in to NITRC;
    instead, visit the following link with a web browser:
    [`https://www.nitrc.org/frs/download.php/16017/acpcdetect_V2.2_Linux_x86_64_Ubuntu_22.04.01.tar.gz`](https://www.nitrc.org/frs/download.php/16017/acpcdetect_V2.2_Linux_x86_64_Ubuntu_22.04.01.tar.gz)

-   The FSL installation script

    Access to script "`fslinstaller.py`" should be performed
    through manual registration to the FSL software:
    [https://fsl.fmrib.ox.ac.uk/fsldownloads_registration/](https://fsl.fmrib.ox.ac.uk/fsldownloads_registration/)

The container may then be built simply using eg.:

```
docker build --tag mrtrix3-plus3p . --build-arg MAKE_JOBS=4
```

## Updating the container

There are two distinct situations in which the contents of this repository
may need to be updated:

### On a change to *MRtrix3* that necessitates an update to the container dependencies

1.  Follow the instructions at `/minify/README.md`.

### On a tagged update to *MRtrix3*

1.  Modify `Dockerfile` and `minify/Dockerfile_MRtrix3`
    to explicitly check out the most recent tag.

2.  Create a corresponding tag for this repository.

3.  Revert `DOckerfile` and `minify/DOckerfile_MRtrix3`
    to check out the `master` branch of *MRtrix3*.

## Third party software details

### Analysis of Functional NeuroImages (AFNI)

*Website*: https://afni.nimh.nih.gov/
*Citation*: R.W. Cox. AFNI: software for analysis and visualization of functional magnetic resonance neuroimages. Comput. Biomed. Res., 29 (1996), pp. 162-173.

-   `3dAutomask`
    *Invoked by MRtrix3*: `dwi2mask 3dautomask`

### Advanced Normalisation Tools (ANTs)

*Website*: https://stnava.github.io/ANTs/
*Citation*: B.B. Avants, N.J. Tustison, G. Song, P.A. Cook, A. Klein, J.C. Gee. A reproducible evaluation of ANTs similarity metric performance in brain image registration. Neuroimage 2011;54(3):2033-44.

-   `N4BiasFieldCorrection`
    *Invoked by MRtrix3*: `dwibiascorrect ants`
    *Citation*: Tustison, N.; Avants, B.; Cook, P.; Zheng, Y.; Egan, A.; Yushkevich, P. & Gee, J. N4ITK: Improved N3 Bias Correction. IEEE Transactions on Medical Imaging, 2010, 29, 1310-1320

-   `antsRegistration`, `antsRegistrationSyNQuick.sh`, `antsApplyTransforms`
    *Invoked by MRtrix3*: `dwi2mask b02template`

-   `antsBrainExtraction.sh`
    *Invoked by MRtrix3*: `dwi2mask ants`

### Automatic Registration Toolbox (ART)

*Website*: https://www.nitrc.org/projects/art

-   `acpcdetect`
    *Invoked by MRtrix3*: `5ttgen hsvs`
    *Citation*: Ardekani, B.; Bachman, A.H. Model-based automatic detection of the anterior and posterior commissures on MRI scans. NeuroImage, 2009, 46(3), 677-682

### FreeSurfer

*Website*: https://surfer.nmr.mgh.harvard.edu/
*Citation*: Fischl, B. Freesurfer. NeuroImage, 2012, 62(2), 774-781

-   `mri_synthstrip`
    *Invoked by MRtrix3*: `dwi2mask synthstrip`
    *Citation*: A. Hoopes, J. S. Mora, A. V. Dalca, B. Fischl, M. Hoffmann. SynthStrip: Skull-Stripping for Any Brain Image. NeuroImage, 2022, 260, 119474

### FMRIB Software Library (FSL)

*Website*: https://www.fmrib.ox.ac.uk/fsl
*Citation*: Smith, S. M.; Jenkinson, M.; Woolrich, M. W.; Beckmann, C. F.; Behrens, T. E.; Johansen-Berg, H.; Bannister, P. R.; De Luca, M.; Drobnjak, I.; Flitney, D. E.; Niazy, R. K.; Saunders, J.; Vickers, J.; Zhang, Y.; De Stefano, N.; Brady, J. M. & Matthews, P. M. Advances in functional and structural MR image analysis and implementation as FSL. NeuroImage, 2004, 23, S208-S219

-   `bet`
    *Invoked by MRtrix3*: `dwi2mask bet`, `5ttgen fsl`
    *Citation*: Smith, S. M. Fast robust automated brain extraction. Human Brain Mapping, 2002, 17, 143-155

-   `fast`
    *Invoked by MRtrix3*: `5ttgen fsl`, `5ttgen hsvs`, `dwibiascorrect fsl`
    *Citation*: Zhang, Y.; Brady, M. & Smith, S. Segmentation of brain MR images through a hidden Markov random field model and the expectation-maximization algorithm. IEEE Transactions on Medical Imaging, 2001, 20, 45-57

-   `run_first_all`
    *Invoked by MRtrix3*: `5ttgen fsl`, `5ttgen hsvs`, labelsgmfirst`
    *Citation*: Patenaude, B.; Smith, S. M.; Kennedy, D. N. & Jenkinson, M. A Bayesian model of shape and appearance for subcortical brain segmentation. NeuroImage, 2011, 56, 907-922

-   `flirt`, `fnirt`
    *Invoked by MRtrix3*: `dwi2mask b02template`

-   `topup`, `applytopup`
    *Invoked by MRtrix3*: `dwifslpreproc`
    *Citation*: Andersson, J. L.; Skare, S. & Ashburner, J. How to correct susceptibility distortions in spin-echo echo-planar images: application to diffusion tensor imaging. NeuroImage, 2003, 20, 870-888

-   `eddy`
    *Invoked by MRtrix3*: `dwifslpreproc`
    *Citations*:
    -   Andersson, J. L. & Sotiropoulos, S. N. An integrated approach to correction for off-resonance effects and subject movement in diffusion MR imaging. NeuroImage, 2015, 125, 1063-1078
    -   Andersson, J. L. R.; Graham, M. S.; Zsoldos, E. & Sotiropoulos, S. N. Incorporating outlier detection and replacement into a non-parametric framework for movement and distortion correction of diffusion MR images. NeuroImage, 2016, 141, 556-572
    -   Andersson, J. L. R.; Graham, M. S.; Drobnjak, I.; Zhang, H.; Filippini, N. & Bastiani, M. Towards a comprehensive framework for movement and distortion correction of diffusion MR images: Within volume movement. NeuroImage, 2017, 152, 450-466

-   `eddy_quad`
    *Invoked by MRtrix3*: `dwifslpreproc`
    *Citation*: Bastiani, M.; Cottaar, M.; Fitzgibbon, S.P.; Suri, S.; Alfaro-Almagro, F.; Sotiropoulos, S.N.; Jbabdi, S.; Andersson, J.L.R. Automated quality control for within and between studies diffusion MRI data using a non-parametric framework for movement and distortion correction. NeuroImage, 2019, 184, 801-812
