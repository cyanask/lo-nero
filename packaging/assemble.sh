#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Assemble the release from the two verified, mounted TDF images.
set -euo pipefail
umask 022
export LC_ALL=C
unset ZIPOPT COPY_EXTENDED_ATTRIBUTES
export COPYFILE_DISABLE=1
root=$(cd "$(dirname "$0")/.." && pwd -P)
[[ $# == 4 ]] || { echo 'Usage: assemble.sh APP_VOLUME ZH_VOLUME SAL_DYLIB EMPTY_IMAGE_DIRECTORY' >&2; exit 2; }
base=$(cd "$1" && pwd -P)/LibreOffice.app
lang=$(cd "$2" && pwd -P)/'LibreOffice Language Pack.app/Contents/Resources/tarball.tar.bz2'
sal=$3
recent=$(dirname "$sal")/libNeroRecent.dylib
[[ -f "$recent" && "$(lipo -archs "$recent")" == arm64 ]] || exit 2
codesign --verify --strict "$recent"
[[ -f "$lang" && -f "$sal" && ! -e "$4" && ! -L "$4" ]] || exit 2
command -v msgfmt >/dev/null
codesign --verify --strict --deep "$base"
codesign -dvv "$base" 2>&1 | grep -Fx 'TeamIdentifier=7P5S3ZLCN7'
grep -Fx 'buildid=bce0998afefdbc355585ca324285661a2170ba77' "$base/Contents/Resources/versionrc"
[[ "$(shasum -a 256 "$lang" | cut -d' ' -f1)" == 88a18a6ae05af599279439cb24e43aba8cc492d69284799718ba274bd26011f0 ]]
[[ "$(lipo -archs "$sal")" == arm64 ]]
codesign --verify --strict "$sal"
# Only install a same-ABI build into the release copy.
cmp <(nm -gUj "$base/Contents/Frameworks/libuno_sal.dylib.3" | sort) <(nm -gUj "$sal" | sort)
mkdir "$4"
dest=$(cd "$4" && pwd -P)
app="$dest/L.O.- Nero.app"
c="$app/Contents"
r="$c/Resources"
ditto --norsrc --noextattr --noacl "$base" "$app"
chmod -R u+w "$app"
tar -xjf "$lang" -C "$app" --no-same-owner
ditto --norsrc --noextattr --noacl "$root/overlay" "$r"
install -m 755 "$sal" "$c/Frameworks/libuno_sal.dylib.3"
install -m 644 "$root/branding/main.icns" "$r/main.icns"
install -m 755 "$recent" "$c/Frameworks/libNeroRecent.dylib"
bash "$root/packaging/recent-services.sh" "$r/services/services.rdb" "$r/services/compact.new" '$LO_LIB_DIR/libNeroRecent.dylib'
mv "$r/services/compact.new" "$r/services/services.rdb"
msgfmt --check-format "$root/i18n/sfx.zh-CN.po" -o "$r/resource/zh_CN/LC_MESSAGES/sfx.mo"
# Reuse the native compact UI metrics without changing document locales.
ln -s zh_CN "$r/resource/en_GB"
ln -s zh-CN "$r/help/en-GB"
for f in Langpack-zh-CN.xcd res/registry_zh-CN.xcd res/fcfg_langpack_zh-CN.xcd; do
    sed 's/zh-CN/en-GB/g' "$r/registry/$f" > "$r/registry/${f/zh-CN/en-GB}"
done
sed -f "$root/packaging/font.sed" "$base/Contents/Resources/registry/main.xcd" > "$r/registry/main.xcd"
[[ "$(shasum -a 256 "$r/registry/main.xcd" | cut -d' ' -f1)" == fc22a96c24d251e4286fc687d0562eb86fdc122bde0401554a614e6cbe19f543 ]]
for theme in sifr_svg sifr_dark_svg; do
    archive="$r/config/images_$theme.zip"
    (cd "$root/themes/$theme"; find cmd res -type f -name '*.svg' | sort | zip -X -q "$archive" -@)
    unzip -tq "$archive" >/dev/null
done
sed -e 's/^Logo=1$/Logo=0/' -e 's/^CrashDumpEnable=true$/CrashDumpEnable=false/' "$base/Contents/Resources/sofficerc" > "$r/sofficerc"
sed 's/^Vendor=.*/Vendor=cyanask (independent build)/' "$base/Contents/Resources/versionrc" > "$r/versionrc"
install -m 644 "$root/SOURCES.md" "$r/LO-Nero-SOURCES.md"
install -m 644 "$root/NOTICE.md" "$r/LO-Nero-NOTICE.md"
id=io.github.cyanask.lo-nero
# Do not write generated Python bytecode into sealed app resources.
plutil -insert LSEnvironment -xml '<dict><key>PYTHONDONTWRITEBYTECODE</key><string>1</string></dict>' "$c/Info.plist"
plutil -replace CFBundleIdentifier -string "$id" "$c/Info.plist"
plutil -replace CFBundleName -string 'L.O.- Nero' "$c/Info.plist"
plutil -insert CFBundleDisplayName -string 'L.O.- Nero' "$c/Info.plist"
# Keep a separate identity from the official app and its Finder extensions.
for ext in "$c"/PlugIns/*.appex "$c"/Library/Spotlight/*.mdimporter; do
    sub=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$ext/Contents/Info.plist")
    plutil -replace CFBundleIdentifier -string "$id.${sub##*.}" "$ext/Contents/Info.plist"
    codesign --force --sign - --timestamp=none --preserve-metadata=entitlements "$ext"
done
# Ad hoc integrity seals, not Developer ID or notarization.
chmod -R a+rX "$app"
codesign --force --sign - --timestamp=none --preserve-metadata=entitlements "$app"
codesign --verify --strict --deep --verbose=1 "$app"
ln -s /Applications "$dest/Applications"
install -m 644 "$root/INSTALL.txt" "$dest/安装说明.txt"
echo "Assembled $app"
