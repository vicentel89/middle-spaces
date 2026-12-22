#!/bin/bash
# Builds MiddleSpaces.app for Apple silicon and Intel.
#   ./build.sh         build the app
#   ./build.sh --zip   also create dist/MiddleSpaces.zip, ready for a GitHub release
#
# macOS ties the Accessibility permission to the signature. With an ad hoc signature it asks
# again after every build. To avoid that, sign with a code signing certificate of your own:
#   SIGN_IDENTITY="My Certificate" ./build.sh
set -euo pipefail
cd "$(dirname "$0")"

APP=MiddleSpaces.app
DEFAULT_IDENTITY="MiddleSpaces Local"

find_identity() {
    if [[ -n "${SIGN_IDENTITY:-}" ]]; then
        echo "$SIGN_IDENTITY"
    elif security find-identity -p codesigning | grep -q "\"$DEFAULT_IDENTITY\""; then
        echo "$DEFAULT_IDENTITY"
    else
        echo "-"   # ad hoc
    fi
}

binaries=()
for arch in arm64 x86_64; do
    options=(-c release --product MiddleSpaces --triple "$arch-apple-macosx13.0" --scratch-path ".build/$arch")
    swift build "${options[@]}"
    binaries+=("$(swift build "${options[@]}" --show-bin-path)/MiddleSpaces")
done

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp Info.plist "$APP/Contents/"
lipo -create "${binaries[@]}" -output "$APP/Contents/MacOS/MiddleSpaces"
codesign --force --sign "$(find_identity)" "$APP"
echo "Built $PWD/$APP"

if [[ "${1:-}" == "--zip" ]]; then
    mkdir -p dist
    ditto -c -k --keepParent "$APP" dist/MiddleSpaces.zip
    echo "Created $PWD/dist/MiddleSpaces.zip"
fi
