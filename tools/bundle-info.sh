#!/usr/bin/env bash
# Writes info.json of an artifact bundle: one library for each folder in it
# that is named after a Linux system, e.g. x86_64-unknown-linux-gnu.
set -euo pipefail
cd "$1"
variants=
for library in *-linux-gnu/libastroeph.a; do
  variants+=${variants:+,}'
        {
          "path": "'$library'",
          "supportedTriples": ["'${library%/*}'"],
          "staticLibraryMetadata": {
            "headerPaths": ["include"],
            "moduleMapPath": "include/module.modulemap"
          }
        }'
done
cat > info.json <<JSON
{
  "schemaVersion": "1.0",
  "artifacts": {
    "CAstroEph": {
      "type": "staticLibrary",
      "version": "0.1.0",
      "variants": [$variants
      ]
    }
  }
}
JSON
