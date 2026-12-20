#!/usr/bin/env bash
# Genera el PDF didáctico sobre Ollama y VS Code.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"

render_markdown_pdf \
  ollama-vscode.md \
  ollama-vscode.html \
  ollama-vscode.pdf \
  doc-ollama-vscode

echo "PDF listo: docs/ollama-vscode.pdf"
