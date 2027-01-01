#!/usr/bin/env bash
# Genera los diagramas Mermaid y el PDF didáctico de Rust.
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
config="$ROOT/diagramas/mermaid/rust/config.json"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ -x "$chrome" ]]; then
  export PUPPETEER_EXECUTABLE_PATH="$chrome"
fi
shopt -s nullglob
for fuente in "$ROOT/diagramas/mermaid/rust/"*.mmd; do
  nombre="$(basename "$fuente" .mmd)"
  "$MMDC" \
    -i "$fuente" \
    -o "$ROOT/diagramas/export/rust-${nombre}.svg" \
    -b white \
    -c "$config"
done
python3 "$ROOT/scripts/fix-rust-loop-svg.py" \
  "$ROOT/diagramas/export/rust-cargo-compile.svg" \
  L_corregir_ciclo_0 corregir ciclo
python3 "$ROOT/scripts/fix-rust-loop-svg.py" \
  "$ROOT/diagramas/export/rust-canal-hilos.svg" \
  L_procesar_ciclo_0 procesar ciclo left
python3 "$ROOT/scripts/fix-rust-edges-svg.py" \
  "$ROOT/diagramas/export"/rust-*.svg

render_markdown_pdf \
  rust.md \
  rust.html \
  rust.pdf \
  doc-rust \
  2

echo "PDF listo: docs/rust.pdf"
