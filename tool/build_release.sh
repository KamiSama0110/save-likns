#!/usr/bin/env bash
# Compila el APK de release y lo copia a dist/ con el nombre de la app.
#
# Uso:
#   ./tool/build_release.sh              # un APK por arquitectura (recomendado)
#   ./tool/build_release.sh universal    # un solo APK para todas las arquitecturas
set -euo pipefail

APP_NAME="SaveLinks"

cd "$(dirname "$0")/.."

VERSION="$(sed -nE 's/^version:[[:space:]]*([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' pubspec.yaml | head -n 1)"
if [ -z "$VERSION" ]; then
  echo "No pude leer la versión en pubspec.yaml" >&2
  exit 1
fi

SRC="build/app/outputs/flutter-apk"
DIST="dist"
MODE="${1:-split}"

rm -rf "$SRC"
mkdir -p "$DIST"

copy_apk() {
  local source="$1" abi="$2"
  local dest="$DIST/${APP_NAME}-${VERSION}-${abi}.apk"
  cp "$source" "$dest"
  echo "✓ $dest ($(du -h "$dest" | cut -f1))"
}

if [ "$MODE" = "universal" ]; then
  flutter build apk --release
  [ -f "$SRC/app-release.apk" ] || { echo "No se encontró $SRC/app-release.apk" >&2; exit 1; }
  copy_apk "$SRC/app-release.apk" "universal"
else
  flutter build apk --release --split-per-abi
  count=0
  for apk in "$SRC"/app-*-release.apk; do
    [ -f "$apk" ] || continue
    abi="$(basename "$apk" .apk)"
    abi="${abi#app-}"
    abi="${abi%-release}"
    copy_apk "$apk" "$abi"
    count=$((count + 1))
  done
  [ "$count" -gt 0 ] || { echo "No se encontraron APK en $SRC" >&2; exit 1; }
fi
