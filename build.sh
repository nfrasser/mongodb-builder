#!/bin/bash

set -e
cd /mongodb

python3 -m pip install --upgrade pip
python3 -m pip install -r etc/pip/compile-requirements.txt

# --ssl=off                    no OpenSSL
# --enable-http-client=off     no libcurl (only used for free monitoring)
./buildscripts/scons.py \
  install-core \
  --ssl=off \
  --enable-http-client=off \
  -j "${SCONS_JOBS:-12}" \
  LINKFLAGS='-static-libstdc++' \
  CC=/usr/bin/gcc \
  CXX=/usr/bin/g++

cd build/install/bin
strip mongo mongod mongos
