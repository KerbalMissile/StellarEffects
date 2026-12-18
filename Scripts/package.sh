#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CSPROJ="$ROOT/Source/StellarEffects.csproj"
NAME="StellarEffects"

VERSION="$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' "$CSPROJ" | head -n 1)"

if [ -z "$VERSION" ]; then
    echo "Could not read <Version> from $CSPROJ"
    exit 1
fi

if ! command -v zip >/dev/null 2>&1; then
    echo "zip is required to create the package."
    exit 1
fi

echo "Packaging $NAME v$VERSION"
echo

"$ROOT/Scripts/build.sh" "$@"

STAGE="$ROOT/Packages/stage"
DEST="$STAGE/GameData/$NAME"
ZIP="$ROOT/Packages/$NAME-v$VERSION.zip"

rm -rf "$STAGE"
rm -f "$ZIP"
mkdir -p "$DEST"

cp -r "$ROOT/Plugins" "$DEST/Plugins"
cp -r "$ROOT/Shaders" "$DEST/Shaders"

(cd "$STAGE" && zip -qr "$ZIP" GameData)

rm -rf "$STAGE"

echo
echo "Done: Packages/$NAME-v$VERSION.zip"
