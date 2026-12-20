#!/usr/bin/env bash
# Genera el PDF de migración medallón con ADF y elastic pool SQL.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  migracion-datos-medallon-adf.md \
  migracion-datos-medallon-adf.html \
  migracion-datos-medallon-adf.pdf \
  doc-migracion-medallon

echo "PDF listo: docs/migracion-datos-medallon-adf.pdf"
