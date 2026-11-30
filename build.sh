#!/usr/bin/env bash
# 打包可刷入的模块 zip：module/ 下的文件 + 根目录 README.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="$(sed -n 's/^version=//p' "$ROOT/module/module.prop" | tr -d '\r')"
OUT_DIR="${OUT_DIR:-$ROOT/dist}"
OUT="$OUT_DIR/Disable_ZUI_CABL_${VERSION}.zip"

mkdir -p "$OUT_DIR"
rm -f "$OUT"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

cp "$ROOT/module/module.prop" "$ROOT/module/post-fs-data.sh" \
   "$ROOT/module/service.sh" "$ROOT/module/uninstall.sh" "$STAGE/"
cp "$ROOT/README.md" "$STAGE/README.md"

chmod 644 "$STAGE/module.prop" "$STAGE/README.md"
chmod 755 "$STAGE/post-fs-data.sh" "$STAGE/service.sh" "$STAGE/uninstall.sh"

( cd "$STAGE" && zip -X -q "$OUT" module.prop post-fs-data.sh service.sh uninstall.sh README.md )

echo "built: $OUT"
if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$OUT"
else
    shasum -a 256 "$OUT"
fi
