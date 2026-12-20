#!/usr/bin/env bash
# Genera el PDF didáctico sobre NGINX en Linux.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  nginx-linux.md \
  nginx-linux.html \
  nginx-linux.pdf \
  doc-nginx-linux

echo "PDF listo: docs/nginx-linux.pdf"
