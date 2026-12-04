#!/usr/bin/env bash
set -euo pipefail
GAME_DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$GAME_DIR/play.sh"
