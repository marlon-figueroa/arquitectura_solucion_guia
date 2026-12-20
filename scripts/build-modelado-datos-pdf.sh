#!/usr/bin/env bash
# Regenera los diagramas ER y el PDF de modelado, normalización e índices.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_plantuml \
  diagramas/uml/er-pedidos-conceptual.puml \
  diagramas/uml/er-pedidos-logico.puml

render_markdown_pdf \
  modelado-datos-er-normalizacion.md \
  modelado-datos-er-normalizacion.html \
  modelado-datos-er-normalizacion.pdf \
  doc-modelado-datos

echo "PDF listo: docs/modelado-datos-er-normalizacion.pdf"
