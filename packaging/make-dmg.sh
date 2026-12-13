#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail
[[ $# == 2 && -d "$1" && ! -e "$2" && ! -L "$2" && "$2" == *.dmg ]] || { echo 'Usage: make-dmg.sh IMAGE_DIRECTORY NEW_FILE.dmg' >&2; exit 2; }
codesign --verify --strict --deep "$1/L.O.- Nero.app"
[[ "$(readlink "$1/Applications")" == /Applications ]]
[[ -f "$1/安装说明.txt" ]]
hdiutil create -volname "L.O.- Nero" -srcfolder "$1" -fs HFS+ -format UDZO -imagekey zlib-level=9 "$2"
hdiutil verify "$2"
shasum -a 256 "$2"
