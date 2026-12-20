#!/usr/bin/env bash
# Regenera los diagramas 4+1 y el PDF de la guía de arquitectura.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_plantuml \
  diagramas/uml/cuatro-mas-uno.puml \
  diagramas/uml/cuatro-mas-uno-escenarios.puml \
  diagramas/uml/cuatro-mas-uno-logica.puml \
  diagramas/uml/cuatro-mas-uno-proceso.puml \
  diagramas/uml/cuatro-mas-uno-desarrollo.puml \
  diagramas/uml/cuatro-mas-uno-fisica.puml \
  diagramas/uml/cuatro-mas-uno-secuencia.puml

render_markdown_pdf \
  arquitectura-4-mas-1.md \
  arquitectura-4-mas-1.html \
  arquitectura-4-mas-1.pdf \
  doc-arquitectura-4-mas-1

echo "PDF listo: docs/arquitectura-4-mas-1.pdf"
