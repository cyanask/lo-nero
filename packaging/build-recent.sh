#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Use the headers from the same release as the bundled UI. No library is rebuilt in place.
set -euo pipefail
[[ $# == 3 && -d "$1" && -d "$2/Contents/Frameworks" && ! -e "$3" && ! -L "$3" ]] ||
    { echo 'Usage: build-recent.sh CONFIGURED_CORE STOCK_APP NEW_DYLIB' >&2; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd -P)
src=$(cd "$1" && pwd -P)
app=$(cd "$2" && pwd -P)
fw="$app/Contents/Frameworks"
out=$(cd "$(dirname "$3")" && pwd -P)/$(basename "$3")
grep -Fx 'buildid=bce0998afefdbc355585ca324285661a2170ba77' "$app/Contents/Resources/versionrc" >/dev/null
[[ "$(shasum -a 256 "$fw/libmergedlo.dylib" | cut -d' ' -f1)" == c6374d31e6b7c01d71bbb1979cdfac686dc473f1225a97205f39fc1a64db160a ]]
cd "$src"
grep -Fx '#define ENABLE_MERGELIBS_MORE 1' config_host/config_options.h >/dev/null
if [[ ! -f workdir/UnoApiHeadersTarget/offapi/normal.done || ! -f workdir/UnoApiHeadersTarget/udkapi/normal.done ]]; then
    make_cmd="${GNUMAKE:-$(command -v gmake || command -v make)}"
    "$make_cmd" -j5 -f Makefile.gbuild UnoApi_offapi
fi
sdk=$(xcrun --show-sdk-path)
xcrun clang++ -std=c++20 -O2 -arch arm64 -mmacosx-version-min=11.0 -stdlib=libc++ -isysroot "$sdk" \
 -DAARCH64 -DCPPU_ENV=gcc3 -DMACOSX -DMAC_OS_X_VERSION_MAX_ALLOWED=110000 -DMAC_OS_X_VERSION_MIN_REQUIRED=110000 -DNDEBUG -DNO_PTHREAD_PRIORITY -DOSL_DEBUG_LEVEL=0 -DUNIX -DUNX -D_PTHREADS -D_REENTRANT -DLIBO_INTERNAL_ONLY \
 -fvisibility=hidden -fvisibility-inlines-hidden -fPIC -fstack-protector-strong -fno-strict-aliasing -Wall -Wextra \
 -Iinclude -Iconfig_host -Iworkdir/UnoApiHeadersTarget/udkapi/normal -Iworkdir/UnoApiHeadersTarget/offapi/normal -Iworkdir/UnpackedTarball/boost -Isfx2/source/control \
 -dynamiclib -Wl,-headerpad_max_install_names -Wl,-dead_strip -install_name @rpath/libNeroRecent.dylib "$root/src/startcenter/recentlist.cxx" "$fw/libmergedlo.dylib" "$fw/libuno_cppu.dylib.3" "$fw/libuno_sal.dylib.3" -o "$out"
while IFS= read -r dep; do
    install_name_tool -change "$dep" "@executable_path/../Frameworks/${dep##*/}" "$out"
done < <(otool -L "$out" | awk '/^[[:space:]]+@____/ { print $1 }')
if otool -L "$out" | grep -q '@____'; then exit 4; fi
codesign --force --sign - --timestamp=none "$out"
codesign --verify --strict "$out"
shasum -a 256 "$out"
