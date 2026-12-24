#!/usr/bin/env bash
# Writes the address and the checksums of a release into Package.swift.
#
#   tools/set-release.sh VERSION FOLDER
#
# FOLDER holds CAstroEph.xcframework.zip and CAstroEph.artifactbundle.zip.
set -euo pipefail
version=$1
folder=$(cd "$2" && pwd)
cd "$(dirname "$0")/.."
sum() { sha256sum "$folder/$1.zip" | cut -d ' ' -f 1; }
address=https://github.com/Astroeph/astroeph-swift/releases/download/$version
sed -i \
  -e "s#^let downloads = .*#let downloads = \"$address\"#" \
  -e "/^let compiled = \"CAstroEph.xcframework\"/{n;s/^let checksum = .*/let checksum = \"$(sum CAstroEph.xcframework)\"/}" \
  -e "/^let compiled = \"CAstroEph.artifactbundle\"/{n;s/^let checksum = .*/let checksum = \"$(sum CAstroEph.artifactbundle)\"/}" \
  Package.swift
grep -c "$version\|$(sum CAstroEph.xcframework)\|$(sum CAstroEph.artifactbundle)" Package.swift | grep -qx 3
