#!/bin/bash

set -e
cd /mongodb

# GCC 12 (MongoDB 7.0 requires GCC >= 11.3, which CentOS/Rocky 8's system GCC 8 does not meet)
source /opt/rh/gcc-toolset-12/enable

python3 -m pip install --upgrade pip
python3 -m pip install -r etc/pip/compile-requirements.txt

./buildscripts/scons.py \
  install-core \
  --ssl=off \
  --linker=gold \
  -j "${SCONS_JOBS:-12}" \
  LINKFLAGS='-static-libstdc++ -static-libgcc'

cd build/install/bin
strip mongos mongod
