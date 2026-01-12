ARG MAKE_JOBS="1"
ARG DEBIAN_FRONTEND="noninteractive"

# Build final image
FROM debian:bookworm AS final

RUN apt-get -qq update \
    && apt-get install -yq --no-install-recommends \
        bc \
        ca-certificates \
        curl \
        dc \
        libfftw3-single3 \
        libfftw3-double3 \
        libgomp1 \
        liblapack3 \
        libpng16-16 \
        libquadmath0 \
        libtiff5-dev \
        pipx \
        python3 \
        python3-pip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=mrtrix3_minify:mrtrix3 /opt/mrtrix3 /opt/mrtrix3
COPY --from=mrtrix3_minify:afni /opt/afni /opt/afni
COPY --from=mrtrix3_minify:ants /opt/ants /opt/ants
COPY --from=mrtrix3_minify:art /opt/art /opt/art
COPY --from=mrtrix3_minify:fsl /opt/fsl /opt/fsl
COPY --from=mrtrix3_minify:freesurfer /opt/freesurfer /opt/freesurfer
COPY --from=mrtrix3_minify:mni /opt/mni /opt/mni

COPY commands.sh /commands.sh
COPY mrtrix.conf /etc/mrtrix.conf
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
    PATH="/opt/mrtrix3/build/bin:/opt/afni:/opt/ants/bin:/opt/art/bin:/opt/freesurfer/bin:/opt/fsl/share/fsl/bin:$PATH"

ENTRYPOINT ["/bin/bash"]

