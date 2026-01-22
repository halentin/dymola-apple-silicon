FROM rockylinux:8.6

# Dymola Version
ENV DYMOLA_VERSION=2025
ENV DYMOLA_DISTRIBUTION=1

# Install GCC 11 toolset and basic tools
RUN dnf update -y && \
    dnf install -y sudo gcc-toolset-11 glibc wget tar xz

# Enable GCC 11 by default
ENV PATH=/opt/rh/gcc-toolset-11/root/usr/bin:$PATH
ENV LD_LIBRARY_PATH=/opt/rh/gcc-toolset-11/root/usr/lib64

# Create developer user for X11 forwarding (UID 1000 matches typical macOS user)
RUN mkdir -p /home/developer /etc/sudoers.d && \
    echo "developer:x:1000:1000:Developer,,,:/home/developer:/bin/bash" >> /etc/passwd && \
    echo "developer:x:1000:" >> /etc/group && \
    echo "developer ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/developer && \
    chmod 0440 /etc/sudoers.d/developer && \
    chown -R 1000:1000 /home/developer

ENV HOME=/home/developer

# Copy installation files & license
COPY installer/linux_x86_64 ${HOME}/dymola-rpms
COPY license/dymola.lic ${HOME}/.dassaultsystemes/dymola/dymola.lic

# Enable PowerTools and EPEL for additional dependencies
RUN dnf install -y dnf-plugins-core epel-release && \
    dnf config-manager --set-enabled powertools

# Install X11, XCB (Qt 6.7.1 requirements), and graphics libraries
RUN dnf install -y \
    # Core X11
    libX11 libXext libXrender libXrandr libXtst libXi \
    libXcursor libXdamage libXcomposite libXfixes \
    libICE libSM libxkbcommon libxkbcommon-x11 libxkbfile \
    # XCB libraries (required by Qt 6.7.1)
    libxcb xcb-util xcb-util-cursor xcb-util-image \
    xcb-util-keysyms xcb-util-renderutil xcb-util-wm \
    # OpenGL/Mesa
    mesa-libGL mesa-libGLU mesa-libEGL libglvnd-opengl \
    # Other dependencies
    fontconfig freetype alsa-lib libvorbis \
    nspr nss nss-util libatomic libgit2

# Install Dymola RPM (ignore Qt6 dependency errors - Dymola bundles Qt)
RUN cd ${HOME}/dymola-rpms && \
    rpm -ivh --nodeps dymola-${DYMOLA_VERSION}.${DYMOLA_DISTRIBUTION}-1.x86_64.rpm

# Create symlink to dymola binary
RUN ln -sf /opt/dymola-2025x-x86_64/bin64/dymola /usr/local/bin/dymola

# Environment variables
ENV LD_LIBRARY_PATH=/opt/dymola-2025x-x86_64/bin/lib64:/opt/rh/gcc-toolset-11/root/usr/lib64
ENV DYMOLA=/opt/dymola-2025x-x86_64
ENV MODELICAPATH=/opt/dymola-2025x-x86_64/Modelica
ENV LIBGL_ALWAYS_INDIRECT=1

WORKDIR ${HOME}

# Cleanup and fix permissions
RUN rm -rf ${HOME}/dymola-rpms && \
    chown -R 1000:1000 ${HOME}/.dassaultsystemes

USER developer
CMD [ "/bin/bash" ]
