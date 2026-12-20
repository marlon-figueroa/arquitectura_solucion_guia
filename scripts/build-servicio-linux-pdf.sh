#!/usr/bin/env bash
# Genera el PDF didáctico sobre servicios en Linux (systemd).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  servicio-linux.md \
  servicio-linux.html \
  servicio-linux.pdf \
  doc-servicio-linux

echo "PDF listo: docs/servicio-linux.pdf"
