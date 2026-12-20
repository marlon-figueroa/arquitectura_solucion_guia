#!/usr/bin/env bash
# Genera el PDF didáctico sobre el uso de qwen3.5:9b.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  qwen3.5-9b.md \
  qwen3.5-9b.html \
  qwen3.5-9b.pdf \
  doc-qwen35-9b

echo "PDF listo: docs/qwen3.5-9b.pdf"
