#!/usr/bin/env bash
# Genera el PDF didáctico sobre el uso de gemma4:e4b-it-qat.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  gemma4-e4b-it-qat.md \
  gemma4-e4b-it-qat.html \
  gemma4-e4b-it-qat.pdf \
  doc-gemma4-e4b-it-qat

echo "PDF listo: docs/gemma4-e4b-it-qat.pdf"