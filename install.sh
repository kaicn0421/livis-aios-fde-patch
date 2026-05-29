#!/usr/bin/env bash
# LIVIS AIOS 0.2.0 (aios-fde patch) — one-click installer
# Usage:
#   bash install.sh                  # install to /Applications/
#   bash install.sh --user            # install to ~/Applications/
#   bash install.sh --keep-downloaded # also keep the .app under ~/Downloads/

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_SRC="$HERE/LIVIS AIOS.app"
ZIP_SRC="$HERE/LIVIS-AIOS-0.2.0-aios-fde-mac.zip"
TARGET_DIR="/Applications"
KEEP_DL=false

for arg in "$@"; do
  case "$arg" in
    --user) TARGET_DIR="$HOME/Applications"; mkdir -p "$TARGET_DIR" ;;
    --keep-downloaded) KEEP_DL=true ;;
    -h|--help)
      sed -n '2,8p' "$0"; exit 0 ;;
  esac
done

echo "[install] target: $TARGET_DIR"

# 1) Get the .app — either next to this script, or unzipped from the bundled zip
if [ ! -d "$APP_SRC" ] && [ -f "$ZIP_SRC" ]; then
  echo "[install] extracting $(basename "$ZIP_SRC") ..."
  ditto -x -k "$ZIP_SRC" "$HERE"
fi
if [ ! -d "$APP_SRC" ]; then
  echo "[install] ERROR: cannot find 'LIVIS AIOS.app' or zip beside this script" >&2
  exit 1
fi

# 2) Copy into target
APP_DST="$TARGET_DIR/LIVIS AIOS.app"
echo "[install] copying app to $APP_DST ..."
rm -rf "$APP_DST"
cp -a "$APP_SRC" "$APP_DST"

# 3) Strip macOS quarantine flag so it launches without Gatekeeper friction
echo "[install] removing quarantine attribute ..."
xattr -dr com.apple.quarantine "$APP_DST" 2>/dev/null || true

# 4) Re-sign ad-hoc in case the bundle path changed
echo "[install] ad-hoc re-sign ..."
codesign --force --deep --sign - "$APP_DST" >/dev/null 2>&1 || true

# 5) Pre-create user dirs so first-run repair has nothing critical to do
mkdir -p "$HOME/Documents/LIVIS/aios-memory"/{events,index,identity,lib}
mkdir -p "$HOME/Library/Application Support/aios-memory/lib"
mkdir -p "$HOME/Library/Application Support/LIVIS AIOS/skills"
mkdir -p "$HOME/Library/Application Support/LIVIS AIOS/logs"

echo ""
echo "✅ LIVIS AIOS installed at: $APP_DST"
echo ""
echo "下一步："
echo "  1. open '$APP_DST'   （首次启动会自动 bootstrap：约 5 秒）"
echo "  2. 在 UI 里填入 DeepSeek API key（必填）"
echo "  3. 可选：Doubao ASR App ID + Token（开启语音输入）"
echo "  4. 实测："
echo "     curl http://127.0.0.1:8786/aios/diagnose | jq"
echo ""

if [ "$KEEP_DL" = "false" ]; then
  echo "[install] cleanup: removing local copy beside installer"
  rm -rf "$APP_SRC" 2>/dev/null || true
fi
