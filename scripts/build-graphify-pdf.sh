#!/usr/bin/env bash
# Genera los diagramas Mermaid y el PDF didáctico de Graphify.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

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
config="$ROOT/diagramas/mermaid/graphify/config.json"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ -x "$chrome" ]]; then
  export PUPPETEER_EXECUTABLE_PATH="$chrome"
fi
shopt -s nullglob
for fuente in "$ROOT/diagramas/mermaid/graphify/"*.mmd; do
  nombre="$(basename "$fuente" .mmd)"
  "$MMDC" \
    -i "$fuente" \
    -o "$ROOT/diagramas/export/graphify-${nombre}.svg" \
    -b white \
    -c "$config"
done
python3 "$ROOT/scripts/fix-rust-edges-svg.py" \
  "$ROOT/diagramas/export"/graphify-*.svg

render_markdown_pdf \
  graphify.md \
  graphify.html \
  graphify.pdf \
  doc-graphify \
  2

echo "PDF listo: docs/graphify.pdf"
