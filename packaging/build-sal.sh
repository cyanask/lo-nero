#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Reproduce the release SAL changes in a fresh, user-provided build tree.
set -euo pipefail
[[ $# == 2 && -d "$1" && ! -e "$2" && ! -L "$2" ]] || { echo 'Usage: build-sal.sh INPUTS NEW_BUILD_DIRECTORY' >&2; exit 2; }
[[ "$(uname -sm)" == 'Darwin arm64' ]]
root=$(cd "$(dirname "$0")/.." && pwd -P)
inputs=$(cd "$1" && pwd -P)
(cd "$inputs"; shasum -a 256 -c "$root/upstream/core.sha256")
(cd "$inputs/tarballs"; shasum -a 256 -c "$root/upstream/build-deps.sha256")
mkdir "$2"
D=$(cd "$2" && pwd -P)
[[ "$D" != *" "* && "$inputs" != *" "* ]] || { echo 'Use build and input paths without spaces.' >&2; exit 1; }
export LC_ALL=C LANG=C TMPDIR="$D" CLANG_MODULE_CACHE_PATH="$D/clang-modules"
export SDKROOT="$(xcrun --show-sdk-path)"
export MAKE="${GNUMAKE:-$(command -v gmake || command -v make)}"
export GNUMAKE="$MAKE"
"$MAKE" --version | grep -E 'GNU Make (4\.[4-9]|[5-9]\.)'
export PYTHON="${PYTHON:-$(command -v python3.13)}"
export PYTHON_FOR_BUILD="$PYTHON" PYTHONDONTWRITEBYTECODE=1
export PKG_CONFIG="${PKG_CONFIG:-$(command -v pkg-config)}"
cd "$D"
tar -xJf "$inputs/libreoffice-26.8.0.3.tar.xz"
cd libreoffice-26.8.0.3
./configure \
  --enable-release-build \
  --disable-debug \
  --disable-dbgutil \
  --disable-symbols \
  --with-macosx-version-min-required=11.0 \
  --with-vendor="The Document Foundation" \
  --enable-mergelibs=more \
  --without-java \
  --without-junit \
  --without-doxygen \
  --disable-odk \
  --disable-firebird-sdbc \
  --disable-postgresql-sdbc \
  --without-help \
  --with-parallelism=6 \
  --with-external-tar="$inputs/tarballs" \
  --with-system-zlib \
  --disable-cipher-openssl-backend \
  --disable-ccache \
  --disable-werror
"$MAKE" -j6 -f Makefile.gbuild Library_sal
patch -p1 -i "$root/patches/nero-macos.patch"
for f in file.cxx system.cxx; do cmp "$root/src/sal/osl/unx/$f" "sal/osl/unx/$f"; done
"$MAKE" -j6 -C sal Library_sal
out="$D/libuno_sal.dylib.3"
install -m 755 instdir/LibreOffice.app/Contents/Frameworks/libuno_sal.dylib.3 "$out"
codesign --verify --strict "$out"
shasum -a 256 "$out"
