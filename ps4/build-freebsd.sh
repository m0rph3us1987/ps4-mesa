#!/bin/sh
# Build this Mesa checkout natively on PS4 FreeBSD 15.
set -eu

src_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
build_dir=${BUILD_DIR:-"$src_dir/build"}
jobs=${JOBS:-3}

export PATH="/usr/local/llvm19/bin:$PATH"
export LLVM_CONFIG=/usr/local/llvm19/bin/llvm-config
export CC=${CC:-clang}
export CXX=${CXX:-clang++}
export PYTHON=${PYTHON:-/usr/local/bin/python3.12}

set -- \
  --prefix=/usr/local \
  --libdir=lib \
  --buildtype=release \
  -Dplatforms=x11 \
  -Dgallium-drivers=llvmpipe,r300,r600,radeonsi \
  -Dvulkan-drivers= \
  -Dglx=dri \
  -Degl=enabled \
  -Dgbm=enabled \
  -Dgles1=enabled \
  -Dgles2=enabled \
  -Dglvnd=disabled \
  -Dvalgrind=disabled \
  -Dlmsensors=disabled \
  -Dbuild-tests=false \
  -Damd-use-llvm=true \
  -Dtools= \
  -Dandroid-libbacktrace=disabled \
  -Dmicrosoft-clc=disabled

if [ -f "$build_dir/build.ninja" ]; then
  meson setup --reconfigure "$build_dir" "$src_dir" "$@"
else
  meson setup "$build_dir" "$src_dir" "$@"
fi

ninja -C "$build_dir" -j "$jobs"
