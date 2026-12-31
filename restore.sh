#!/bin/bash
# 將 parts/ 內的分割檔還原成 Bruno.app，安裝到 ~/Applications（不需要管理員權限）
set -euo pipefail

cd "$(dirname "$0")"
DEST="${1:-$HOME/Applications}"
TMP_ZIP="$(mktemp -d)/Bruno.zip"

echo "==> 合併分割檔..."
cat parts/Bruno.zip.part-* > "$TMP_ZIP"

echo "==> 驗證 SHA-256..."
EXPECTED="$(awk '{print $1}' Bruno.zip.sha256)"
ACTUAL="$(shasum -a 256 "$TMP_ZIP" | awk '{print $1}')"
if [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "❌ 檔案校驗失敗（檔案可能下載不完整）"
  echo "   預期: $EXPECTED"
  echo "   實際: $ACTUAL"
  exit 1
fi
echo "    OK"

mkdir -p "$DEST"
if [ -d "$DEST/Bruno.app" ]; then
  echo "==> 移除舊的 $DEST/Bruno.app"
  rm -rf "$DEST/Bruno.app"
fi

echo "==> 解壓縮到 $DEST ..."
ditto -x -k "$TMP_ZIP" "$DEST"
rm -f "$TMP_ZIP"

echo "==> 移除下載隔離屬性（quarantine）..."
xattr -dr com.apple.quarantine "$DEST/Bruno.app" 2>/dev/null || true

echo "==> 驗證程式簽章..."
if codesign --verify --deep --strict "$DEST/Bruno.app" 2>/dev/null; then
  echo "    簽章 OK"
else
  echo "    ⚠️ 簽章驗證失敗，app 可能無法開啟"
fi

echo ""
echo "✅ 完成！Bruno.app 已安裝到：$DEST/Bruno.app"
echo "   開啟方式：open \"$DEST/Bruno.app\""
