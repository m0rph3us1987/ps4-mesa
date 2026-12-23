#!/bin/sh
# Install the PS4 FreeBSD build over the package-provided Gallium libraries.
set -eu

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root" >&2
  exit 1
fi

src_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
build_dir=${BUILD_DIR:-"$src_dir/build"}
stage=$(mktemp -d /tmp/mesa-ps4-install.XXXXXX)
trap 'rm -rf "$stage"' 0

DESTDIR="$stage" ninja -C "$build_dir" install

lib_dir="$stage/usr/local/lib"
test -f "$lib_dir/libgallium-26.2.2.so"
cp -f "$lib_dir/libgallium-26.2.2.so" /usr/local/lib/

for name in libEGL_mesa.so.0 libGLX_mesa.so.0 libGLX_indirect.so.0 libgbm.so.1; do
  if [ -f "$lib_dir/$name" ]; then
    cp -f "$lib_dir/$name" /usr/local/lib/
  fi
done

for name in radeonsi_dri.so r600_dri.so r300_dri.so swrast_dri.so kms_swrast_dri.so; do
  if [ -f "$lib_dir/dri/$name" ]; then
    cp -f "$lib_dir/dri/$name" /usr/local/lib/dri/
  fi
done

echo "Installed Mesa $(cat "$src_dir/VERSION") Gallium libraries"
