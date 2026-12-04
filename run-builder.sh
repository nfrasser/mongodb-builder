#!/bin/bash
set -e

MONGO_VERSION="${MONGO_VERSION:-4.4.32}"
SRC="r$MONGO_VERSION"
TARGET="mongodb-linux-x86_64-${MONGO_VERSION}"
BIN="$TARGET/bin"
mongoSrcUrl="https://github.com/mongodb/mongo/archive/refs/tags/$SRC.tar.gz"

mongoSrcFolder="mongo-$SRC"
[ ! -f "${SRC}.tar.gz" ] && curl -L -C - -O "$mongoSrcUrl"
[ ! -d $mongoSrcFolder ] && tar -xzf "${SRC}.tar.gz"
echo "{\"version\": \"${MONGO_VERSION}\"}" > $mongoSrcFolder/version.json

podman run --memory=32g --rm -i -v $(pwd)/$mongoSrcFolder:/mongodb mongodb-builder

mkdir -p $BIN
mv "$mongoSrcFolder/build/install/bin/mongo" "$mongoSrcFolder/build/install/bin/mongos" "$mongoSrcFolder/build/install/bin/mongod" $BIN
tar -czf "$TARGET.tgz" $TARGET
