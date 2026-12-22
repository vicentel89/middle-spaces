#!/bin/bash
# Compila MiddleSpaces.app en esta carpeta
set -e
cd "$(dirname "$0")"
APP=MiddleSpaces.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp Info.plist "$APP/Contents/"
swiftc -O main.swift -o "$APP/Contents/MacOS/MiddleSpaces"
# Certificado propio del llavero: la identidad no cambia al recompilar y macOS conserva el permiso
codesign --force -s "MiddleSpaces Local" "$APP"
echo "Listo: $(pwd)/$APP"
