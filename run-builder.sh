#!/bin/bash
set -e

MONGO_VERSION="${MONGO_VERSION:-6.0.30}"
SRC="r$MONGO_VERSION"
TARGET="mongodb-linux-x86_64-${MONGO_VERSION}"
BIN="$TARGET/bin"
mongoSrcUrl="https://github.com/mongodb/mongo/archive/refs/tags/$SRC.tar.gz"

mongoSrcFolder="mongo-$SRC"
[ ! -f "${SRC}.tar.gz" ] && curl -L -C - -O "$mongoSrcUrl"
[ ! -d $mongoSrcFolder ] && tar -xzf "${SRC}.tar.gz"
# --ssl=off builds fail to link without this (see the patch for details); skip if already applied
patch="$(dirname "$(readlink -f "$0")")/0001-Build-ssl_peer_info-when-ssl-is-off.patch"
if ! patch -d $mongoSrcFolder -p1 -R --dry-run -s -f < "$patch" > /dev/null 2>&1; then
  patch -d $mongoSrcFolder -p1 -s < "$patch"
fi
echo "{\"version\": \"${MONGO_VERSION}\"}" > $mongoSrcFolder/version.json

podman run --memory=32g --rm -i -v $(pwd)/$mongoSrcFolder:/mongodb mongodb-builder

mkdir -p $BIN
for b in mongod mongos mongo; do
  if [ -f "$mongoSrcFolder/build/install/bin/$b" ]; then mv "$mongoSrcFolder/build/install/bin/$b" $BIN; fi
done
tar -czf "$TARGET.tgz" $TARGET
