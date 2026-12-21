#!/usr/bin/env bash
# Regenera los diagramas del agente y el PDF de skills, rules, agentes y MCP.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_plantuml \
  diagramas/uml/agente-capas.puml \
  diagramas/uml/agente-secuencia.puml

render_markdown_pdf \
  skills-rules-agentes-mcp.md \
  skills-rules-agentes-mcp.html \
  skills-rules-agentes-mcp.pdf \
  doc-skills-rules-agentes-mcp

echo "PDF listo: docs/skills-rules-agentes-mcp.pdf"
