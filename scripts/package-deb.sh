#!/usr/bin/env bash
set -euo pipefail

tag=${1:?usage: package-deb.sh TAG ARCH BINARY OUTPUT_DIR}
arch=${2:?Debian architecture is required}
binary=${3:?Path to the compiled binary is required}
output=${4:?Output directory is required}

version=${tag#v}
if [[ $tag == "$version" || ! $version =~ ^[0-9][0-9A-Za-z.+~-]*$ || ( $arch != amd64 && $arch != arm64 ) ]]; then
  echo 'Expected a v-prefixed Debian version and an amd64 or arm64 binary.' >&2
  exit 2
fi
# A tilde sorts before the stable version in Debian's package ordering.
if [[ ${version%%+*} == *-* ]]; then
  version=${version/-/"~"}
fi
dpkg --validate-version "$version"

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
install -d -m 0755 "$stage" "$stage/DEBIAN"
install -D -m 0755 -- "$binary" "$stage/usr/bin/focusgate"
install -D -m 0644 -- "$root/focusgate.example.yaml" "$stage/usr/share/doc/focusgate/examples/focusgate.example.yaml"
cat > "$stage/DEBIAN/control" <<EOF
Package: focusgate
Version: $version
Architecture: $arch
Section: utils
Priority: optional
Depends: ca-certificates
Maintainer: Harshit Sharma <164781433+harshitthek@users.noreply.github.com>
Homepage: https://github.com/harshitthek/focusgate
Description: Low-memory notification and feed router
EOF
chmod 0644 "$stage/DEBIAN/control"

mkdir -p -- "$output"
dpkg-deb --root-owner-group --build "$stage" "$output/focusgate-$tag-linux-$arch.deb"
