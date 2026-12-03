#!/bin/bash

set -e
cd /mongodb

# --- Python dependencies via Poetry ---
# Poetry is pre-installed in the Docker image.
# Install only the compile and core dependency groups needed for building.
poetry install --no-root --only compile,core

# --- Install Bazel (via the project's install script) ---
python3.12 buildscripts/install_bazel.py
export PATH="$HOME/.local/bin:$PATH"

export GIT_PYTHON_REFRESH=quiet

# --- Extract version from version.json for Bazel ---
MONGO_VERSION=$(python3.12 -c "import json; print(json.load(open('version.json'))['version'])")

# --- Generate enterprise module stubs for community build ---
# The source tarball doesn't include the proprietary enterprise module, but
# some BUILD targets unconditionally reference enterprise packages. This creates
# minimal stub BUILD.bazel files so Bazel analysis succeeds.
python3.12 /generate_enterprise_stubs.py

# --- Patch toolchain to allow /mongodb as a builtin include path ---
# Bazel's header validation rejects absolute paths not listed in the toolchain's
# cxx_builtin_include_directories. The 'includes' attribute in cc_library rules
# (e.g. libbson) generates absolute -isystem paths under /mongodb/. This sed adds
# the workspace root so those headers pass validation.
#
# Note this may change in future MongoDB versions if the toolchain is updated,
# but should be safe for 8.0.x releases.
sed -i '/"\/usr\/include",/a\    "/mongodb",' \
  bazel/toolchains/cc/mongo_linux/mongo_toolchain_flags_v4.bzl

# --- Build mongod + mongos (the "install-core" target) via Bazel ---
# bazelisk reads .bazelversion and .bazeliskrc to fetch the correct
# MongoDB-patched Bazel binary automatically.
#   --config=opt           optimized release-like build
#   --config=local         disables remote execution (MongoDB internal cluster)
#   --build_enterprise=False   community edition, no enterprise module needed
#   --jobs                 (must follow --config=local, which sets --jobs=auto)
#                          Bazel defaults to one job per core, which exhausts the
#                          container's memory limit on large hosts and stalls the build
bazel build \
  //:install-core \
  --config=opt \
  --config=local \
  --jobs="${BAZEL_JOBS:-12}" \
  --build_enterprise=False \
  --define=MONGO_VERSION="$MONGO_VERSION"

# --- Strip and copy the resulting binaries to the mounted volume ---
cd bazel-bin/install-core/bin
strip mongos mongod
mkdir -p /mongodb/output/bin
cp -f mongod mongos /mongodb/output/bin/
chmod u+w /mongodb/output/bin/mongod /mongodb/output/bin/mongos
