# Graph Report - arquitectura_solucion_guia  (2027-01-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 86 nodes · 126 edges · 14 communities (6 shown, 8 thin omitted)
- Extraction: 88% EXTRACTED · 12% INFERRED · 0% AMBIGUOUS · INFERRED: 15 edges (avg confidence: 0.55)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `9d2536c0`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 11
- Community 12
- Community 13

## God Nodes (most connected - your core abstractions)
1. `render_markdown_pdf()` - 18 edges
2. `scripts` - 16 edges
3. `render_plantuml()` - 7 edges
4. `reroute()` - 5 edges
5. `ensure_node_modules()` - 5 edges
6. `main()` - 3 edges
7. `node_box()` - 3 edges
8. `node_geom()` - 3 edges
9. `path_points()` - 3 edges
10. `main()` - 3 edges

## Surprising Connections (you probably didn't know these)
- `build-ollama-vscode-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-ollama-vscode-pdf.sh → scripts/lib/common.sh
- `build-qwen35-9b-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-qwen35-9b-pdf.sh → scripts/lib/common.sh
- `build-servicio-linux-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-servicio-linux-pdf.sh → scripts/lib/common.sh
- `build-gemma4-e4b-it-qat-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-gemma4-e4b-it-qat-pdf.sh → scripts/lib/common.sh
- `build-laravel-pulse-pdf.sh script` --calls--> `render_markdown_pdf()`  [EXTRACTED]
  scripts/build-laravel-pulse-pdf.sh → scripts/lib/common.sh

## Import Cycles
- None detected.

## Communities (14 total, 8 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.24
Nodes (8): main(), node_box(), main(), node_geom(), path_points(), reroute(), main(), node_box()

### Community 1 - "Community 1"
Cohesion: 0.12
Nodes (16): scripts, pdf, pdf:arquitectura-4-mas-1, pdf:bash, pdf:gemma4-e4b-it-qat, pdf:graphify, pdf:laravel-pulse, pdf:migracion-medallon (+8 more)

### Community 2 - "Community 2"
Cohesion: 0.20
Nodes (6): build-arquitectura-4-mas-1-pdf.sh script, build-modelado-datos-pdf.sh script, build-olap-warehouse-lake-pdf.sh script, build-pdf.sh script, ensure_plantuml(), render_plantuml()

### Community 4 - "Community 4"
Cohesion: 0.25
Nodes (3): build-gemma4-e4b-it-qat-pdf.sh script, ensure_pandoc(), common.sh script

### Community 5 - "Community 5"
Cohesion: 0.33
Nodes (6): description, devDependencies, puppeteer-core@^26.3.0, name, private, puppeteer-core

### Community 6 - "Community 6"
Cohesion: 0.70
Nodes (5): build-bash-pdf.sh script, build-graphify-pdf.sh script, build-rust-pdf.sh script, ensure_node_modules(), render_markdown_pdf()

## Knowledge Gaps
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `scripts` connect `Community 1` to `Community 5`?**
  _High betweenness centrality (0.097) - this node is a cross-community bridge._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.125 - nodes in this community are weakly interconnected._
- **Why does `render_markdown_pdf()` connect `Community 6` to `Community 2`, `Community 4`, `Community 7`, `Community 8`, `Community 9`, `Community 10`, `Community 11`, `Community 12`, `Community 13`?**
  _High betweenness centrality (0.076) - this node is a cross-community bridge._
- **Why does `puppeteer-core` connect `Community 5` to `Community 3`?**
  _High betweenness centrality (0.058) - this node is a cross-community bridge._