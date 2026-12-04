#!/bin/bash

set -e
cd /mongodb

python3 -m pip install --upgrade pip
# Python 3.6 lacks dataclasses (used by SConstruct); the backport is a no-op on 3.7+
python3 -m pip install dataclasses
python3 -m pip install -r etc/pip/compile-requirements.txt

# --ssl=off                    no OpenSSL
# --enable-free-mon=off        no free monitoring
# --enable-http-client=off     no libcurl
# Legacy install mode (the 4.2 default): binaries are written to the source root.
./buildscripts/scons.py \
  mongod mongos mongo \
  --ssl=off \
  --enable-free-mon=off \
  --enable-http-client=off \
  -j "${SCONS_JOBS:-12}" \
  LINKFLAGS='-static-libstdc++' \
  CC=/usr/bin/gcc \
  CXX=/usr/bin/g++

strip mongo mongod mongos
