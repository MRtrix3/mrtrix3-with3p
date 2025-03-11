# Minification process for *MRtrix3* container that includes third-party dependencies

The instructions provided in this page are exclusively for developers
seeking to propagate changes to third-party dependencies
into the "`mrtrix3-with3p` container.
The end product of the process detailed below
is updated versions of the text files contained in directory "`filelists/`",
which list only those files that need to be retained with the installation
of a particular third-party neuroimaging software during container construction
to facilitate successful execution of *MRtrix3* commands.
These files should only need to be updated if:

-   An *MRtrix3* update introduces a new feature that invokes some new external software tool not previously utilised;
-   A requisite update occurs in one of these external softwares.

-----

1.  Install Docker however it must be installed for your particular
    operating system / Linux flavour.

2.  Install the `docker` and `neurodocker` Python packages.

    ````
    pip install docker neurodocker
    ````

3.  Manually download a subset of external dependencies
    that are not automatically downloaded by the Docker build process:

    -   The ART ACPCDetect tool

        This cannot be downloaded directly via e.g. `wget`,
        as it requires logging in to NITRC;
        instead, visit the following link with a web browser:
        [`https://www.nitrc.org/frs/download.php/16017/acpcdetect_V2.2_Linux_x86_64_Ubuntu_22.04.01.tar.gz`](https://www.nitrc.org/frs/download.php/16017/acpcdetect_V2.2_Linux_x86_64_Ubuntu_22.04.01.tar.gz)

    -   The FSL installation script

        Obtaining script "`fslinstaller.py`" necessitates manual registration to the FSL software:
        [https://fsl.fmrib.ox.ac.uk/fsldownloads_registration/](https://fsl.fmrib.ox.ac.uk/fsldownloads_registration/).

4.  Download test data necessary for minification process.

    ```
    curl -fL -# https://github.com/MRtrix3/script_test_data/archive/master.tar.gz | tar xz
    ```

    Note that depending on the version of MRtrix3 for which a minified container is being built,
    it is possible that a different branch of the script test data repository may need to be downloaded.

5.  Update files `Dockerfile_*` within this sub-directory as necessary
    to install the desired versions of external software packages.

6.  If necessary, update the *MRtrix3* `git` committish within file `Dockerfile_MRtrix3`
    so that the container will clone and build a specific version of the *MRtrix3* code base.
    For instance, rebuilding a dependency container to reflect addition of a new feature in some branch.
    Note however that such a change should *not* be included in any update commit to this repository.

7.  Build Docker image for `neurodocker minify`, with complete installations of external packages.

    The build process is now split into multiple intermediate images
    so that the intermediate images are explicitly written to disk,
    reducing peak RAM requirements (which was otherwise > 64GB).
    These commands are run from inside the "`minify/`" sub-directory
    in which this README file resides.

    ```
    docker build --tag mrtrix3_minify:afni --file Dockerfile_AFNI .
    docker build --tag mrtrix3_minify:ants --file Dockerfile_ANTs --build-arg MAKE_JOBS=4 .
    docker build --tag mrtrix3_minify:art --file Dockerfile_ART .
    docker build --tag mrtrix3_minify:freesurfer --file Dockerfile_FreeSurfer .
    docker build --tag mrtrix3_minify:fsl --file Dockerfile_FSL .
    docker build --tag mrtrix3_minify:mni --file Dockerfile_MNI .
    docker build --tag mrtrix3_minify:mrtrix3 --file Dockerfile_MRtrix3 --build-arg MAKE_JOBS=4 .
    docker build --tag mrtrix3_minify:all .
    ```

    The `MAKE_JOBS` argument controls how many cores are used for compilation of ANTs and *MRtrix3*.
    The final `docker build` call does not require the `--file`` option;
    it will utilise the file called `Dockerfile`, which is the default operation.

8.  Create a minified version of the Docker image.

    ```
    docker run --rm -itd --name mrtrix3 --security-opt=seccomp:unconfined --volume $(pwd)/script_test_data-master:/mnt mrtrix3_minify:all
    neurodocker minify --dir /opt --container mrtrix3 "bash commands.sh"
    docker export mrtrix3 | docker import - mrtrix3_minify:final
    docker stop mrtrix3
    ```

    Note that the version of the `script_test_data` repository utilised here may need to be changed
    if building prospective minified tarballs for future *MRtrix3* versions.

9.  Generate lists of the contents of the minified versions of each third-party dependency.

    ```
    docker run --rm -itd --workdir /opt --name mrtrix3 \
        --volume $(pwd)/filelists:/output mrtrix3_minify:final bash
    docker exec mrtrix3 bash -c "cd afni/ && find . \( -type f -o -type l \) -print > /output/AFNI.txt"
    docker exec mrtrix3 bash -c "cd ants/ && find . \( -type f -o -type l \) -print > /output/ANTs.txt"
    docker exec mrtrix3 bash -c "cd art/ && find . \( -type f -o -type l \) -print > /output/ART.txt"
    docker exec mrtrix3 bash -c "cd freesurfer/ && find . \( -type f -o -type l \) -print > /output/FreeSurfer.txt"
    docker exec mrtrix3 bash -c "cd fsl/ && find . \( -type f -o -type l \) -print > /output/FSL.txt"
    docker stop mrtrix3
    ```

10. Commit the updated contents of these files to this repository.

    Typically, if a branch on the main *MRtrix3* repository
    involves changes to the third-party dependencies,
    those corresponding changes should be made within this repository
    within an equivalently named feature branch,
    with those changes merged to `master` / `dev` on this repository
    at the same time at which the Pull Request on the main *MRtrix3* repository is merged.
