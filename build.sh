#!/bin/bash

set -e
cd /mongodb

# GCC 12 (MongoDB 7.0 requires GCC >= 11.3, which CentOS/Rocky 8's system GCC 8 does not meet)
source /opt/rh/gcc-toolset-12/enable
# (SCons runs with a sanitized PATH, so CC/CXX below must be absolute paths)

python3 -m pip install --upgrade pip
python3 -m pip install -r etc/pip/compile-requirements.txt

./buildscripts/scons.py \
  install-core \
  --ssl=off \
  --linker=gold \
  --disable-warnings-as-errors \
  -j "${SCONS_JOBS:-12}" \
  LINKFLAGS='-static-libstdc++ -static-libgcc' \
  CC=/opt/rh/gcc-toolset-12/root/usr/bin/gcc \
  CXX=/opt/rh/gcc-toolset-12/root/usr/bin/g++

cd build/install/bin
strip mongos mongod
