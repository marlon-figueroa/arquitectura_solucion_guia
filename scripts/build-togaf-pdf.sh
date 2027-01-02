#!/usr/bin/env bash
# Regenera los diagramas TOGAF y el PDF del manual.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_plantuml \
  diagramas/uml/togaf-adm.puml \
  diagramas/uml/togaf-bdat.puml \
  diagramas/uml/togaf-gap.puml \
  diagramas/uml/togaf-hoja-ruta.puml \
  diagramas/uml/togaf-iteraciones.puml \
  diagramas/uml/togaf-entregables.puml \
  diagramas/uml/togaf-repositorio.puml \
  diagramas/uml/togaf-matriz-gaps.puml

ensure_node_modules

MMDC="$ROOT/node_modules/.bin/mmdc"
if [[ ! -x "$MMDC" ]]; then
  npm install
fi
if [[ ! -x "$MMDC" ]]; then
  echo "Hace falta @mermaid-js/mermaid-cli para renderizar los diagramas." >&2
  exit 1
fi

mkdir -p "$ROOT/diagramas/export"
config="$ROOT/diagramas/mermaid/togaf/config.json"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ -x "$chrome" ]]; then
  export PUPPETEER_EXECUTABLE_PATH="$chrome"
fi
"$MMDC" \
  -i "$ROOT/diagramas/mermaid/togaf/enfoque-sistemas.mmd" \
  -o "$ROOT/diagramas/export/togaf-enfoque-sistemas.svg" \
  -b white \
  -c "$config"

render_markdown_pdf \
  togaf.md \
  togaf.html \
  togaf.pdf \
  doc-togaf \
  3

echo "PDF listo: docs/togaf.pdf"
