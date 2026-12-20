#!/usr/bin/env bash
# Regenera los SVG de PlantUML, el PNG de la topología y el PDF de la guía.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

mkdir -p tools diagramas/export docs

render_plantuml \
  diagramas/uml/contexto.puml \
  diagramas/uml/casos-de-uso.puml \
  diagramas/uml/componentes.puml \
  diagramas/uml/bajo-nivel.puml \
  diagramas/uml/clases.puml \
  diagramas/uml/despliegue.puml \
  diagramas/uml/secuencia-interna.puml \
  diagramas/uml/secuencia-interbancaria.puml \
  diagramas/uml/estados.puml \
  diagramas/uml/multiagente.puml \
  diagramas/uml/er-pedidos-conceptual.puml \
  diagramas/uml/er-pedidos-logico.puml

DRAWIO="/Applications/draw.io.app/Contents/MacOS/draw.io"
PNG="$ROOT/diagramas/export/topologia-red-hibrida.png"
if [[ -x "$DRAWIO" ]]; then
  "$DRAWIO" --disable-update -x -f png -s 2 -b 16 --theme light \
    -o "$PNG" \
    "$ROOT/diagramas/drawio/topologia-red-hibrida.drawio"
elif [[ ! -f "$PNG" ]]; then
  echo "No está draw.io y no hay un PNG previo de la topología." >&2
  exit 1
else
  echo "draw.io no está instalado; se conserva el PNG existente." >&2
fi

render_markdown_pdf \
  guia-arquitectura-banca-digital.md \
  guia.html \
  guia-arquitectura-banca-digital.pdf \
  "" \
  3

echo "PDF listo: docs/guia-arquitectura-banca-digital.pdf"
