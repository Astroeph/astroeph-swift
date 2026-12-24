#!/usr/bin/env bash
# Makes the two files that a release offers for download, and prints the lines
# of Package.swift that name them.
#
#   tools/release.sh FOLDER ADDRESS
#
# FOLDER holds what the CI run started by hand has made, each in its folder:
# swift-xcframework, swift-linux-x86_64 and swift-linux-aarch64 (`gh run download RUN -D FOLDER`).
# ADDRESS is where the files will be, without the last slash, e.g.
# https://github.com/OWNER/astroeph-swift/releases/download/0.1.0
set -euo pipefail
tools=$(cd "$(dirname "$0")" && pwd)
folder=$(cd "$1" && pwd)
address=$2
out=$folder/release
rm -rf "$out"
mkdir -p "$out/CAstroEph.artifactbundle"
cp "$folder/swift-xcframework/CAstroEph.xcframework.zip" "$out/"
for system in x86_64 aarch64; do
  # The header is the same in both.
  cp -r "$folder/swift-linux-$system/"* "$out/CAstroEph.artifactbundle/"
done
cmp "$folder/swift-linux-x86_64/include/astroeph.h" "$folder/swift-linux-aarch64/include/astroeph.h"
"$tools/bundle-info.sh" "$out/CAstroEph.artifactbundle"
cd "$out"
zip -qr CAstroEph.artifactbundle.zip CAstroEph.artifactbundle
rm -r CAstroEph.artifactbundle

sum() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1; }
cat <<TEXT
Upload $out/*.zip and put this into Package.swift:

let downloads = "$address"
#if os(macOS)
let compiled = "CAstroEph.xcframework"
let checksum = "$(sum CAstroEph.xcframework.zip)"
#else
let compiled = "CAstroEph.artifactbundle"
let checksum = "$(sum CAstroEph.artifactbundle.zip)"
#endif
TEXT
