#!/usr/bin/env bash
# Regenera los diagramas BIAN y el PDF del manual.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_plantuml \
  diagramas/uml/bian-paisaje.puml \
  diagramas/uml/bian-anatomia.puml \
  diagramas/uml/bian-duenos.puml \
  diagramas/uml/bian-pagos-14.puml \
  diagramas/uml/bian-togaf.puml \
  diagramas/uml/bian-login.puml \
  diagramas/uml/bian-saldo.puml \
  diagramas/uml/bian-interna.puml \
  diagramas/uml/bian-pago.puml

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
config="$ROOT/diagramas/mermaid/bian/config.json"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ -x "$chrome" ]]; then
  export PUPPETEER_EXECUTABLE_PATH="$chrome"
fi
"$MMDC" \
  -i "$ROOT/diagramas/mermaid/bian/capas.mmd" \
  -o "$ROOT/diagramas/export/bian-capas.svg" \
  -b white \
  -c "$config"
"$MMDC" \
  -i "$ROOT/diagramas/mermaid/bian/ciclo-orden.mmd" \
  -o "$ROOT/diagramas/export/bian-ciclo-orden.svg" \
  -b white \
  -c "$config"

render_markdown_pdf \
  bian.md \
  bian.html \
  bian.pdf \
  doc-bian \
  3

echo "PDF listo: docs/bian.pdf"
