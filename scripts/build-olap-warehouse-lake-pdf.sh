#!/usr/bin/env bash
# Regenera los diagramas OLAP y el PDF de warehouse y data lake.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_plantuml \
  diagramas/uml/olap-flujo.puml \
  diagramas/uml/olap-estrella.puml \
  diagramas/uml/olap-copo.puml

render_markdown_pdf \
  olap-warehouse-lake.md \
  olap-warehouse-lake.html \
  olap-warehouse-lake.pdf \
  doc-olap-warehouse-lake

echo "PDF listo: docs/olap-warehouse-lake.pdf"
