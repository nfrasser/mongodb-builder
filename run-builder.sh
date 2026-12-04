#!/bin/bash
set -e

MONGO_VERSION="${MONGO_VERSION:-4.2.25}"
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
mv "$mongoSrcFolder/mongo" "$mongoSrcFolder/mongos" "$mongoSrcFolder/mongod" $BIN
tar -czf "$TARGET.tgz" $TARGET
