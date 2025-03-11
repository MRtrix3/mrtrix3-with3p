ARG MAKE_JOBS="1"
ARG DEBIAN_FRONTEND="noninteractive"

FROM buildpack-deps:bookworm AS base-builder
COPY strip.py /strip.py

FROM base-builder AS mrtrix3-builder
WORKDIR /src/mrtrix3
# Git commitish from which to build MRtrix3.
ARG MRTRIX3_GIT_COMMITISH="dev"
ARG MAKE_JOBS
RUN apt-get -qq update \
    && apt-get install -yq --no-install-recommends \
        cmake \
        libeigen3-dev \
        libfftw3-dev \
        libpng-dev \
        libqt5opengl5-dev \
        libqt5svg5-dev \
        libtiff5-dev \
        ninja-build \
        python3 \
        qtbase5-dev \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*
# Clone, build _and install_ MRtrix3
RUN git clone -b ${MRTRIX3_GIT_COMMITISH} --depth 1 https://github.com/MRtrix3/mrtrix3.git . \
    && cmake -Bbuild -GNinja -DCMAKE_INSTALL_PREFIX=/opt/mrtrix3 --preset=release \
        -DMRTRIX_USE_QT5=ON \
    && cmake --build build \
    && cmake --install build

# Install AFNI
FROM base-builder AS afni-builder
WORKDIR /opt/afni
RUN apt-get -qq update \
    && apt-get install -yq --no-install-recommends \
        curl \
        python3 \
        tcsh
COPY filelists/AFNI.txt /opt/afni/filelist.txt
RUN curl -O https://afni.nimh.nih.gov/pub/dist/bin/misc/@update.afni.binaries \
    && tcsh @update.afni.binaries -package linux_ubuntu_16_64 -bindir /opt/afni \
    && /strip.py /opt/afni /opt/afni/filelist.txt

# Compile and install ANTs
FROM base-builder AS ants-builder
ARG MAKE_JOBS
WORKDIR /src/ants
RUN apt-get -qq update \
    && apt-get install -yq --no-install-recommends \
        cmake \
        make \
    && rm -rf /var/lib/apt/lists/*
COPY filelists/ANTs.txt /src/ants/filelist.txt
RUN curl -fsSL https://github.com/ANTsX/ANTs/archive/v2.5.2.tar.gz \
    | tar xz --strip-components 1 \
    && mkdir build \
    && cd build \
    && cmake \
        -DBUILD_SHARED_LIBS:BOOL=OFF \
        -DBUILD_TESTING:BOOL=OFF \
        -DCMAKE_BUILD_TYPE:STRING=Release \
        -DCMAKE_INSTALL_PREFIX:PATH=/opt/ants \
        -DRUN_LONG_TESTS:BOOL=OFF \
        -DRUN_SHORT_TESTS:BOOL=OFF \
        .. \
    && make -j $MAKE_JOBS \
    && cd ANTS-build \
    && make install \
    && /strip.py /opt/ants /src/ants/filelist.txt \
    && cp /src/ants/ANTSCopyright.txt /opt/ants/ANTSCopyright.txt

    
# Install ART ACPCdetect
FROM base-builder AS art-builder
WORKDIR /opt/art
# TODO Update to 2.2
COPY acpcdetect_V2.1_LinuxCentOS6.7.tar.gz /opt/art/acpcdetect_V2.1_LinuxCentOS6.7.tar.gz
COPY filelists/ART.txt /opt/art/filelist.txt
RUN tar -xf acpcdetect_V2.1_LinuxCentOS6.7.tar.gz \
    && /strip.py /opt/art /opt/art/filelist.txt
COPY ART_license.txt /opt/art/license.txt

# Install FreeSurfer
FROM base-builder AS freesurfer-installer
WORKDIR /opt/freesurfer
COPY filelists/FreeSurfer.txt /opt/freesurfer/filelist.txt
RUN curl -fsSL https://surfer.nmr.mgh.harvard.edu/pub/dist/freesurfer/7.3.2/freesurfer-linux-ubuntu20_amd64-7.3.2.tar.gz \
    | tar xz --strip-components 1 \
    && /strip.py /opt/freesurfer /opt/freesurfer/filelist.txt

# Install FSL
FROM base-builder AS fsl-installer
WORKDIR /src/fsl
RUN apt-get -qq update \
    && apt-get install -yq --no-install-recommends \
        bc \
        dc \
        file \
        libfontconfig1 \
        libfreetype6 \
        libgl1-mesa-dev \
        libgl1-mesa-dri \
        libglu1-mesa-dev \
        libgomp1 \
        libice6 \
        libopenblas0 \
        libxcursor1 \
        libxft2 \
        libxinerama1 \
        libxrandr2 \
        libxrender1 \
        libxt6 \
        python3 \
        sudo \
        wget \
    && rm -rf /var/lib/apt/lists/*
## TODO Currently issue with FSL installer wherein a checksum fails
##   and the installer fails to update;
##   issues with the publicly visible installer script then manifest
## As a patch fix for now, force the update regardless of checksum
#RUN wget https://fsl.fmrib.ox.ac.uk/fsldownloads/fslinstaller.py \
#    && sed -i '/    if checksum:/c\    if False:' fslinstaller.py \
#    && python3 fslinstaller.py -V 6.0.7.7 -d /opt/fsl -m -o
COPY fslinstaller.py /src/fsl/fslinstaller.py
COPY FSL_source.txt /src/fsl/source.txt
COPY filelists/FSL.txt /src/fsl/filelist.txt
RUN sed -i '/    if checksum:/c\    if False:' fslinstaller.py \
    && python3 fslinstaller.py -V 6.0.7.7 -d /opt/fsl -m -o \
    && /strip.py /opt/fsl /src/fsl/filelist.txt \
    && cp /src/fsl/source.txt /opt/fsl/source.txt

# Build final image
FROM debian:bookworm AS final

RUN apt-get -qq update \
    && apt-get install -yq --no-install-recommends \
        bc \
        dc \
        libfftw3-single3 \
        libfftw3-double3 \
        libgomp1 \
        liblapack3 \
        libopengl0 \
        libpng16-16 \
        libqt5core5a \
        libqt5gui5 \
        libqt5network5 \
        libqt5opengl5 \
        libqt5svg5 \
        libqt5widgets5 \
        libquadmath0 \
        libtiff5-dev \
        pipx \
        python3 \
        python3-pip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=mrtrix3-builder /opt/mrtrix3 /opt/mrtrix3
COPY --from=mrtrix3-builder /src/mrtrix3 /src/mrtrix3
COPY --from=afni-builder /opt/afni /opt/afni
COPY --from=ants-builder /opt/ants /opt/ants
COPY --from=art-builder /opt/art /opt/art
COPY --from=fsl-installer /opt/fsl /opt/fsl
COPY --from=freesurfer-installer /opt/freesurfer /opt/freesurfer

WORKDIR /

ENV ANTSPATH=/opt/ants/bin \
    ARTHOME=/opt/art \
    FREESURFER_HOME=/opt/freesurfer \
    FSLDIR=/opt/fsl \
    FSLOUTPUTTYPE=NIFTI_GZ \
    FSLMULTIFILEQUIT=TRUE \
    FSLTCLSH=/opt/fsl/bin/fsltclsh \
    FSLWISH=/opt/fsl/bin/fslwish \
    LD_LIBRARY_PATH=/opt/ants/lib \
    PATH="/opt/mrtrix3/bin:/opt/afni:/opt/ants/bin:/opt/art/bin:/opt/freesurfer/bin:/opt/fsl/share/fsl/bin:$PATH"
