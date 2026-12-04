#!/bin/bash

set -e
cd /mongodb

python3 -m pip install --upgrade pip
# Python 3.6 lacks dataclasses (used by SConstruct); the backport is a no-op on 3.7+
python3 -m pip install dataclasses
python3 -m pip install -r etc/pip/compile-requirements.txt

# --ssl=off                    no OpenSSL
# --enable-http-client=off     no libcurl (only used for free monitoring)
# (requires the ssl_peer_info patch applied by run-builder.sh)
./buildscripts/scons.py \
  install-core \
  --ssl=off \
  --enable-http-client=off \
  -j "${SCONS_JOBS:-12}" \
  LINKFLAGS='-static-libstdc++' \
  CC=/usr/bin/gcc \
  CXX=/usr/bin/g++

cd build/install/bin
for b in mongod mongos mongo; do
  if [ -f $b ]; then strip $b; fi
done
