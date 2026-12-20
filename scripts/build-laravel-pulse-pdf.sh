#!/usr/bin/env bash
# Genera el PDF didáctico sobre Laravel Pulse, el servicio y el tablero de control.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  laravel-pulse.md \
  laravel-pulse.html \
  laravel-pulse.pdf \
  doc-laravel-pulse

echo "PDF listo: docs/laravel-pulse.pdf"
