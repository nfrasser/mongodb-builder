FROM rockylinux:8

RUN dnf install -y dnf-plugins-core && dnf config-manager --set-enabled powertools
RUN dnf install -y gcc-toolset-12-gcc gcc-toolset-12-gcc-c++ gcc-toolset-12-binutils \
    python39 python39-devel python39-pip \
    make xz-devel zlib-devel perl

# MongoDB 7.0.x build scripts need Python >= 3.9; RHEL 8's default python3 is 3.6
RUN alternatives --set python3 /usr/bin/python3.9

ADD build.sh .
ENTRYPOINT ["/build.sh"]
