#!/usr/bin/env bash
# Compiles the library: on a Mac CAstroEph.xcframework for macOS, iOS and the
# iOS simulator, on Linux CAstroEph.artifactbundle for this computer.
# Needs ../astroeph and ../astroeph-c beside this folder; on a Mac also Xcode
# and the Rust targets named below.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
cd "$here/../astroeph-c"
source tools/env.sh
export MACOSX_DEPLOYMENT_TARGET=11.0 IPHONEOS_DEPLOYMENT_TARGET=13.0

lib() { echo "target/$1/release/libastroeph.a"; }

build() { # Rust targets
  for target in "$@"; do
    cargo build --release --target "$target"
    strip -S "$(lib "$target")"
  done
}

headers() { # folder
  mkdir -p "$1"
  cp include/astroeph.h "$1/"
  printf 'module CAstroEph {\n    header "astroeph.h"\n    export *\n}\n' > "$1/module.modulemap"
}

if [ "$(uname -s)" = Darwin ]; then
  build aarch64-apple-darwin x86_64-apple-darwin aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios
  work=target/xcframework
  rm -rf "$work" "$here/CAstroEph.xcframework"
  headers "$work/include"
  mkdir -p "$work/macos" "$work/simulator"
  lipo -create "$(lib aarch64-apple-darwin)" "$(lib x86_64-apple-darwin)" -output "$work/macos/libastroeph.a"
  lipo -create "$(lib aarch64-apple-ios-sim)" "$(lib x86_64-apple-ios)" -output "$work/simulator/libastroeph.a"
  xcodebuild -create-xcframework \
    -library "$work/macos/libastroeph.a" -headers "$work/include" \
    -library "$(lib aarch64-apple-ios)" -headers "$work/include" \
    -library "$work/simulator/libastroeph.a" -headers "$work/include" \
    -output "$here/CAstroEph.xcframework"
else
  target=$(uname -m)-unknown-linux-gnu
  build "$target"
  bundle=$here/CAstroEph.artifactbundle
  rm -rf "$bundle"
  headers "$bundle/include"
  mkdir -p "$bundle/$target"
  cp "$(lib "$target")" "$bundle/$target/"
  "$here/tools/bundle-info.sh" "$bundle"
  echo "$bundle"
fi
