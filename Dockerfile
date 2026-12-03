FROM centos:7

# CentOS 7 is EOL and its mirrors are gone; use the vault/archive repositories.
RUN sed -i -e 's|^mirrorlist=|#mirrorlist=|g' -e 's|^#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*.repo
RUN yum install -y centos-release-scl epel-release && \
    sed -i -e 's|^mirrorlist=|#mirrorlist=|g' -e 's|^#\s*baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-SCLo-*.repo && \
    sed -i -e 's|^metalink=|#metalink=|g' -e 's|^#baseurl=http://download.fedoraproject.org/pub/epel|baseurl=https://archives.fedoraproject.org/pub/archive/epel|g' /etc/yum.repos.d/epel*.repo
RUN yum install -y python3-devel python3-scons devtoolset-8-gcc devtoolset-8-gcc-c++ xz-compat-libs libcurl-devel
RUN yum install -y xz-lzma-compat xz-devel
RUN yum install -y zlib-devel


ADD build.sh .
ENTRYPOINT ["/build.sh"]
