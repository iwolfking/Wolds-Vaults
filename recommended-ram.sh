#!/usr/bin/env bash
set -euo pipefail

# packwiz doesn't support this cfpack feature

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <zip-file> [ram-in-mb]"
  exit 1
fi

ZIP_FILE="$1"
RAM_MB="${2:-8192}"

if [[ ! -f "$ZIP_FILE" ]]; then
  echo "Error: File '$ZIP_FILE' not found."
  exit 1
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

unzip -p "$ZIP_FILE" manifest.json | jq --argjson ram "$RAM_MB" '.minecraft.recommendedRam = $ram' > "$TMP_DIR/manifest.json"
#zip -j -u "$ZIP_FILE" "$TMP_DIR/manifest.json"

zip -d "$ZIP_FILE" manifest.json >/dev/null
zip -j "$ZIP_FILE" "$TMP_DIR/manifest.json" >/dev/null

echo "Updated '$ZIP_FILE' with recommendedRam = ${RAM_MB} MB"
