# Graph Report - arquitectura_solucion_guia  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 92 nodes · 138 edges · 12 communities (7 shown, 5 thin omitted)
- Extraction: 88% EXTRACTED · 12% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.55)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `baccb0c0`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- scripts
- re
- print-pdf.mjs
- render_plantuml
- ensure_node_modules
- render_markdown_pdf
- common.sh
- build-bian-pdf.sh script
- build-gemma4-e4b-it-qat-pdf.sh
- build-laravel-pulse-pdf.sh
- build-nginx-linux-pdf.sh
- build-rust-pdf.sh script

## God Nodes (most connected - your core abstractions)
1. `render_markdown_pdf()` - 20 edges
2. `scripts` - 18 edges
3. `render_plantuml()` - 9 edges
4. `ensure_node_modules()` - 7 edges
5. `reroute()` - 5 edges
6. `build-togaf-pdf.sh script` - 4 edges
7. `build-bian-pdf.sh script` - 4 edges
8. `main()` - 3 edges
9. `node_box()` - 3 edges
10. `node_geom()` - 3 edges

## Surprising Connections (you probably didn't know these)
- `build-nginx-linux-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-nginx-linux-pdf.sh → scripts/lib/common.sh
- `build-gemma4-e4b-it-qat-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-gemma4-e4b-it-qat-pdf.sh → scripts/lib/common.sh
- `build-laravel-pulse-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-laravel-pulse-pdf.sh → scripts/lib/common.sh
- `build-ollama-vscode-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-ollama-vscode-pdf.sh → scripts/lib/common.sh
- `build-servicio-linux-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-servicio-linux-pdf.sh → scripts/lib/common.sh

## Import Cycles
- None detected.

## Communities (12 total, 5 thin omitted)

### Community 0 - "scripts"
Cohesion: 0.11
Nodes (18): scripts, pdf, pdf:arquitectura-4-mas-1, pdf:bash, pdf:bian, pdf:gemma4-e4b-it-qat, pdf:graphify, pdf:laravel-pulse (+10 more)

### Community 1 - "re"
Cohesion: 0.24
Nodes (8): main(), node_box(), main(), node_geom(), path_points(), reroute(), main(), node_box()

### Community 2 - "print-pdf.mjs"
Cohesion: 0.13
Nodes (8): description, devDependencies, puppeteer-core@^26.3.0, name, private, puppeteer-core, htmlPath, pdfPath

### Community 3 - "render_plantuml"
Cohesion: 0.17
Nodes (7): build-arquitectura-4-mas-1-pdf.sh script, build-modelado-datos-pdf.sh script, build-olap-warehouse-lake-pdf.sh script, build-pdf.sh script, build-skills-rules-agentes-mcp-pdf.sh script, ensure_plantuml(), render_plantuml()

### Community 4 - "ensure_node_modules"
Cohesion: 0.29
Nodes (4): build-bash-pdf.sh script, build-graphify-pdf.sh script, build-togaf-pdf.sh script, ensure_node_modules()

### Community 5 - "render_markdown_pdf"
Cohesion: 0.33
Nodes (4): build-migracion-medallon-pdf.sh script, build-qwen35-9b-pdf.sh script, ensure_pandoc(), render_markdown_pdf()

### Community 6 - "common.sh"
Cohesion: 0.33
Nodes (3): build-ollama-vscode-pdf.sh script, build-servicio-linux-pdf.sh script, common.sh script

## Knowledge Gaps
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `scripts` connect `scripts` to `print-pdf.mjs`?**
  _High betweenness centrality (0.100) - this node is a cross-community bridge._
- **Should `scripts` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._
- **Why does `render_markdown_pdf()` connect `render_markdown_pdf` to `render_plantuml`, `ensure_node_modules`, `common.sh`, `build-bian-pdf.sh script`, `build-gemma4-e4b-it-qat-pdf.sh`, `build-laravel-pulse-pdf.sh`, `build-nginx-linux-pdf.sh`, `build-rust-pdf.sh script`?**
  _High betweenness centrality (0.079) - this node is a cross-community bridge._
- **Should `print-pdf.mjs` be split into smaller, more focused modules?**
  _Cohesion score 0.13333333333333333 - nodes in this community are weakly interconnected._