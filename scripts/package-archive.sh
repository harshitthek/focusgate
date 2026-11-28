#!/usr/bin/env bash
set -euo pipefail

tag=${1:?usage: package-archive.sh TAG OS ARCH BINARY OUTPUT_DIR}
os=${2:?Target operating system is required}
arch=${3:?Target architecture is required}
binary=${4:?Path to the compiled binary is required}
output=${5:?Output directory is required}

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
mkdir -p -- "$output"
asset="$output/focusgate-$tag-$os-$arch"

if [[ $os == windows ]]; then
  install -m 0755 -- "$binary" "$stage/focusgate.exe"
  zip -j "$stage/release.zip" "$stage/focusgate.exe" "$root/focusgate.example.yaml" "$root/README.md"
  mv -f -- "$stage/release.zip" "$asset.zip"
else
  install -m 0755 -- "$binary" "$stage/focusgate"
  tar -czf "$asset.tar.gz" -C "$stage" focusgate -C "$root" focusgate.example.yaml README.md
fi
