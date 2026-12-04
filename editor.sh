#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ -x "/Applications/Godot.app/Contents/MacOS/Godot" ]]; then
  GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
elif command -v godot >/dev/null 2>&1; then
  GODOT_BIN="$(command -v godot)"
elif [[ -x "$DIR/.engine/Godot.app/Contents/MacOS/Godot" ]]; then
  GODOT_BIN="$DIR/.engine/Godot.app/Contents/MacOS/Godot"
else
  echo "未找到 Godot 4，可执行: brew install --cask godot"
  exit 1
fi

exec "$GODOT_BIN" --editor --path "$DIR" "$@"
