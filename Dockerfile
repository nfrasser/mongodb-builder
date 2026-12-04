FROM rockylinux:8

# System GCC 8.5 matches what MongoDB 4.4 expects (>= 8.2) and python36 matches the
# era of its pinned pip requirements.
RUN dnf install -y gcc gcc-c++ make python36 python36-devel xz-devel zlib-devel

ADD build.sh .
ENTRYPOINT ["/build.sh"]
