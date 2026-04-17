#!/bin/bash
# Patrasche — Kenney SFX packs auto-installer (macOS/Linux)
# CC0 라이선스, 상업/개인 자유 사용
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_DIR="$ROOT_DIR/assets/sfx/kenney"

mkdir -p "$TARGET_DIR"

PACKS=(
  "ui-audio|https://kenney.nl/media/pages/assets/ui-audio/e19c9b1814-1677590494/kenney_ui-audio.zip"
  "interface-sounds|https://kenney.nl/media/pages/assets/interface-sounds/d23a84242e-1677589452/kenney_interface-sounds.zip"
  "impact-sounds|https://kenney.nl/media/pages/assets/impact-sounds/8aa7b545c9-1677589768/kenney_impact-sounds.zip"
  "digital-audio|https://kenney.nl/media/pages/assets/digital-audio/7492b26e77-1677590265/kenney_digital-audio.zip"
  "casino-audio|https://kenney.nl/media/pages/assets/casino-audio/f578a13f51-1721639069/kenney_casino-audio.zip"
  "rpg-audio|https://kenney.nl/media/pages/assets/rpg-audio/706161bc16-1677590336/kenney_rpg-audio.zip"
)

echo "[Kenney SFX installer] target: $TARGET_DIR"

for entry in "${PACKS[@]}"; do
  name="${entry%%|*}"
  url="${entry#*|}"
  dest="$TARGET_DIR/$name"

  if [ -d "$dest" ] && [ -n "$(ls -A "$dest" 2>/dev/null)" ]; then
    echo "  [skip] $name (already installed)"
    continue
  fi

  tmp="$(mktemp -t kenney-XXXXXX.zip)"
  echo "  [dl]   $name"
  if ! curl -sSL -o "$tmp" "$url"; then
    echo "  [fail] $name — download failed. Manual: $url"
    rm -f "$tmp"
    continue
  fi

  mkdir -p "$dest"
  if ! unzip -q -o "$tmp" -d "$dest"; then
    echo "  [fail] $name — unzip failed. File kept at: $tmp"
    continue
  fi
  rm -f "$tmp"
  echo "  [ok]   $name → $dest"
done

echo "[Kenney SFX installer] done"
