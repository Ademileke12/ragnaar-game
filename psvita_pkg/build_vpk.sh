#!/usr/bin/env bash
# RAGNAAR — PS Vita .vpk Packager Script (requires VitaSDK on PATH / $VITASDK)
set -e

TITLE_ID="RAGN00001"
TITLE_NAME="RAGNAAR"
PKG_DIR="$(cd "$(dirname "$0")" && pwd)"
GAME_ROOT="$(dirname "$PKG_DIR")"

if ! command -v vita-mksfoex >/dev/null 2>&1 || ! command -v vita-pack-vpk >/dev/null 2>&1; then
  echo "ERROR: VitaSDK (vita-mksfoex / vita-pack-vpk) not found."
  echo "Install VitaSDK (https://vitasdk.org/) and source its environment, then re-run:"
  echo "  bash $0 /path/to/eboot.bin"
  exit 1
fi

EBOOT_BIN="${1:-$PKG_DIR/eboot.bin}"
if [ ! -f "$EBOOT_BIN" ]; then
  echo "ERROR: Missing compiled ARM eboot.bin at: $EBOOT_BIN"
  echo "Pass your VitaSDK-compiled eboot.bin as the first argument."
  exit 1
fi

vita-mksfoex -s TITLE_ID="$TITLE_ID" "$TITLE_NAME" "$PKG_DIR/sce_sys/param.sfo"

vita-pack-vpk \
  -s "$PKG_DIR/sce_sys/param.sfo" \
  -b "$EBOOT_BIN" \
  --add "$PKG_DIR/sce_sys/icon0.png=sce_sys/icon0.png" \
  --add "$PKG_DIR/sce_sys/livearea/contents/bg.png=sce_sys/livearea/contents/bg.png" \
  --add "$PKG_DIR/sce_sys/livearea/contents/startup.png=sce_sys/livearea/contents/startup.png" \
  --add "$PKG_DIR/sce_sys/livearea/contents/template.xml=sce_sys/livearea/contents/template.xml" \
  --add "$GAME_ROOT/index.html=index.html" \
  --add "$GAME_ROOT/js=js" \
  --add "$GAME_ROOT/assets=assets" \
  "$GAME_ROOT/ragnaar_psvita.vpk"

echo "Built $GAME_ROOT/ragnaar_psvita.vpk"
