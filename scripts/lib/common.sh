# Funciones compartidas por los scripts de PDF y PlantUML.
# El script que hace source debe definir ROOT como la raíz del repositorio.

ensure_pandoc() {
  if ! command -v pandoc >/dev/null; then
    echo "Hace falta Pandoc para generar el HTML." >&2
    exit 1
  fi
}

ensure_node_modules() {
  if [[ ! -d "$ROOT/node_modules/puppeteer-core" ]]; then
    npm install
  fi
}

ensure_plantuml() {
  mkdir -p "$ROOT/tools" "$ROOT/diagramas/export"
  local jar="$ROOT/tools/plantuml.jar"
  if [[ ! -f "$jar" ]]; then
    echo "Descargando PlantUML..."
    curl -fsSL -o "$jar" \
      "https://github.com/plantuml/plantuml/releases/download/v1.2024.8/plantuml-1.2024.8.jar"
  fi
  if ! command -v java >/dev/null; then
    echo "Hace falta Java para renderizar los diagramas PlantUML." >&2
    exit 1
  fi
  if ! command -v dot >/dev/null; then
    echo "Hace falta Graphviz (dot) para el layout de los diagramas." >&2
    exit 1
  fi
}

# Uso: render_plantuml ruta/relativa.puml [más archivos...]
# -o es relativo al directorio de cada .puml (diagramas/uml → diagramas/export).
render_plantuml() {
  ensure_plantuml
  java -jar "$ROOT/tools/plantuml.jar" -tsvg -charset UTF-8 -o ../export "$@"
}

# Uso: render_markdown_pdf archivo.md archivo.html archivo.pdf [clase-body] [profundidad-toc]
# Los tres primeros son nombres dentro de docs/.
render_markdown_pdf() {
  local md="$1"
  local html="$2"
  local pdf="$3"
  local body_class="${4:-}"
  local toc_depth="${5:-2}"

  ensure_pandoc
  ensure_node_modules

  (
    cd "$ROOT/docs"
    pandoc "$md" \
      --standalone \
      --embed-resources \
      --toc \
      --toc-depth="$toc_depth" \
      -c guia.css \
      --metadata lang=es \
      -o "$html"
  )

  if [[ -n "$body_class" ]]; then
    python3 - "$ROOT/docs/$html" "$body_class" <<'PY'
import pathlib, sys
path = pathlib.Path(sys.argv[1])
body_class = sys.argv[2]
html = path.read_text(encoding="utf-8")
old = "<body>"
new = f'<body class="{body_class}">'
if old not in html:
    raise SystemExit("No se encontró <body> para marcar el documento.")
path.write_text(html.replace(old, new, 1), encoding="utf-8")
PY
  fi

  node "$ROOT/scripts/print-pdf.mjs" \
    "$ROOT/docs/$html" \
    "$ROOT/docs/$pdf"
}
