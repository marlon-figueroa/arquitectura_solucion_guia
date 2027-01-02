# Graph Report - arquitectura_solucion_guia  (2027-01-01)

## Corpus Check
- 27 files · ~288,259 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 62 file(s) not represented in the graph (top: .puml 33, .mmd 26, (none) 1)
- WARNING: 62 of 199 files seen (31%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 89 nodes · 132 edges · 9 communities (7 shown, 2 thin omitted)
- Extraction: 88% EXTRACTED · 12% INFERRED · 0% AMBIGUOUS · INFERRED: 16 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `41e32fbf`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- re
- scripts
- render_plantuml
- print-pdf.mjs
- render_markdown_pdf
- package.json
- ensure_node_modules
- common.sh
- build-olap-warehouse-lake-pdf.sh script

## God Nodes (most connected - your core abstractions)
1. `render_markdown_pdf()` - 19 edges
2. `scripts` - 17 edges
3. `render_plantuml()` - 8 edges
4. `ensure_node_modules()` - 6 edges
5. `reroute()` - 5 edges
6. `build-togaf-pdf.sh script` - 4 edges
7. `build-arquitectura-4-mas-1-pdf.sh script` - 3 edges
8. `build-bash-pdf.sh script` - 3 edges
9. `build-graphify-pdf.sh script` - 3 edges
10. `build-modelado-datos-pdf.sh script` - 3 edges

## Surprising Connections (you probably didn't know these)
- `build-laravel-pulse-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-laravel-pulse-pdf.sh → scripts/lib/common.sh
- `build-migracion-medallon-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-migracion-medallon-pdf.sh → scripts/lib/common.sh
- `build-nginx-linux-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-nginx-linux-pdf.sh → scripts/lib/common.sh
- `build-togaf-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-togaf-pdf.sh → scripts/lib/common.sh
- `build-togaf-pdf.sh script` --calls--> `render_plantuml()`  [EXTRACTED]
  scripts/build-togaf-pdf.sh → scripts/lib/common.sh

## Import Cycles
- None detected.

## Communities (9 total, 2 thin omitted)

### Community 0 - "re"
Cohesion: 0.24
Nodes (8): main(), node_box(), main(), node_geom(), path_points(), reroute(), main(), node_box()

### Community 1 - "scripts"
Cohesion: 0.12
Nodes (17): scripts, pdf, pdf:arquitectura-4-mas-1, pdf:bash, pdf:gemma4-e4b-it-qat, pdf:graphify, pdf:laravel-pulse, pdf:migracion-medallon (+9 more)

### Community 2 - "render_plantuml"
Cohesion: 0.20
Nodes (6): build-arquitectura-4-mas-1-pdf.sh script, build-modelado-datos-pdf.sh script, build-pdf.sh script, build-skills-rules-agentes-mcp-pdf.sh script, ensure_plantuml(), render_plantuml()

### Community 4 - "render_markdown_pdf"
Cohesion: 0.20
Nodes (6): build-gemma4-e4b-it-qat-pdf.sh script, build-ollama-vscode-pdf.sh script, build-qwen35-9b-pdf.sh script, build-servicio-linux-pdf.sh script, ensure_pandoc(), render_markdown_pdf()

### Community 5 - "package.json"
Cohesion: 0.33
Nodes (6): description, devDependencies, puppeteer-core@^26.3.0, name, private, puppeteer-core

### Community 6 - "ensure_node_modules"
Cohesion: 0.22
Nodes (5): build-bash-pdf.sh script, build-graphify-pdf.sh script, build-rust-pdf.sh script, build-togaf-pdf.sh script, ensure_node_modules()

### Community 7 - "common.sh"
Cohesion: 0.25
Nodes (4): build-laravel-pulse-pdf.sh script, build-migracion-medallon-pdf.sh script, build-nginx-linux-pdf.sh script, common.sh script

## Knowledge Gaps
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `scripts` connect `scripts` to `package.json`?**
  _High betweenness centrality (0.098) - this node is a cross-community bridge._
- **Should `scripts` be split into smaller, more focused modules?**
  _Cohesion score 0.11764705882352941 - nodes in this community are weakly interconnected._
- **Why does `render_markdown_pdf()` connect `render_markdown_pdf` to `render_plantuml`, `ensure_node_modules`, `common.sh`, `build-olap-warehouse-lake-pdf.sh script`?**
  _High betweenness centrality (0.077) - this node is a cross-community bridge._
- **Why does `puppeteer-core` connect `package.json` to `print-pdf.mjs`?**
  _High betweenness centrality (0.057) - this node is a cross-community bridge._