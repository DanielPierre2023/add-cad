#!/usr/bin/env bash
# Stage the ADD CAD Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.add-cad-nightly"
mv "$stage/bin/add-cad" "$stage/bin/.add-cad-nightly/add-cad"
cp "$here/nightly-arch-launch.sh" "$stage/bin/add-cad"
chmod 755 "$stage/bin/add-cad"
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
