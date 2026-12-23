#!/bin/bash
set -euo pipefail

# Commit and tag a new version of the Swift package in a clone of dannyhaak/TagDataTranslation-Swift.
# Swift cannot install it from this repository: it needs Package.swift in the root, with the checksum of
# the released library, and it would also try to download the private test repository.
#
# Usage: ./scripts/publish-swift-package.sh <version> <checksum> <clone>

VERSION="$1"
CHECKSUM="$2"
CLONE="$(cd "$3" && pwd)"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || { echo "ERROR: invalid version $VERSION"; exit 1; }
[[ "$CHECKSUM" =~ ^[0-9a-f]{64}$ ]] || { echo "ERROR: invalid checksum $CHECKSUM"; exit 1; }
# a published version must never change
if git -C "$CLONE" ls-remote --exit-code --tags origin "refs/tags/$VERSION" >/dev/null; then
    echo "ERROR: version $VERSION is already published"
    exit 1
fi

rm -rf "$CLONE/Sources" "$CLONE/Tests"
cp -R "$ROOT_DIR/sdk/swift/Sources" "$ROOT_DIR/sdk/swift/Tests" "$CLONE/"
cp "$ROOT_DIR/LICENSING.md" "$CLONE/LICENSE.md"
sed "s/VERSION/$VERSION/g" "$ROOT_DIR/sdk/swift/repository/README.md" > "$CLONE/README.md"
sed -e "s/vVERSION/v$VERSION/" -e "s/\"CHECKSUM\"/\"$CHECKSUM\"/" -e '/publish-swift-package.sh/d' \
    "$ROOT_DIR/sdk/swift/Package.swift" > "$CLONE/Package.swift"

cd "$CLONE"
git add -A
git commit -q -m "TagDataTranslation $VERSION"
git tag "$VERSION"
git push -q --atomic origin HEAD:main "refs/tags/$VERSION"
echo "Published Swift package $VERSION"
