# Arquitectura de solución para banca digital

Guía didáctica de un canal de banca retail híbrido. El caso es **Banco Horizonte**, un banco ficticio: el cliente inicia sesión, consulta el saldo, hace una transferencia interna y ordena un pago interbancario. El canal corre en AWS. El core y el libro mayor siguen en el centro de datos y son el sistema de registro.

## Qué incluye

- [Guía en Markdown](docs/guia-arquitectura-banca-digital.md), con la descripción de la solución, ventajas y desventajas, prácticas de la industria y la lectura de cada diagrama.
- [El mismo contenido en PDF](docs/guia-arquitectura-banca-digital.pdf).
- Diagramas UML 2.5 en [diagramas/uml](diagramas/uml): contexto, casos de uso, componentes, bajo nivel del servicio de transferencias, clases, despliegue, dos secuencias, estados y la capa multiagente.
- Topología de red en [diagramas/drawio/topologia-red-hibrida.drawio](diagramas/drawio/topologia-red-hibrida.drawio), con iconos AWS4 y de red. El PNG exportado está en [diagramas/export](diagramas/export).

La vista de contexto es un diagrama de bloques. La topología no es UML. El resto de las figuras usa un subconjunto de UML 2.5, explicado en la guía.

## Abrir la topología

Abre `diagramas/drawio/topologia-red-hibrida.drawio` con [diagrams.net](https://app.diagrams.net) o con la aplicación draw.io. Esa es la fuente editable. El PNG de `diagramas/export` es la copia que incrusta la guía.

## Regenerar el PDF

Hacen falta Java, Graphviz (`dot`), Pandoc y Google Chrome. La primera vez el script descarga PlantUML en `tools/` e instala `puppeteer-core`.

```bash
bash scripts/build-pdf.sh
```

El PDF queda en `docs/guia-arquitectura-banca-digital.pdf`.

## Servicio en Linux

Hay un segundo documento, aparte del caso bancario: qué es un servicio en Linux con systemd, las unidades `.service` y `systemctl`.

- Fuente: [docs/servicio-linux.md](docs/servicio-linux.md)
- PDF: [docs/servicio-linux.pdf](docs/servicio-linux.pdf)

```bash
bash scripts/build-servicio-linux-pdf.sh
```

Hacen falta Pandoc, Google Chrome y `puppeteer-core`. No hace falta Java ni Graphviz.

## Bash

Guía para programar en Bash: fundamentos, control, operación de archivos, mantenimiento, instalación, seguridad local y monitoreo. Incluye diagramas Mermaid en blanco y negro y 50 prácticas de laboratorio con solución.

- Fuente: [docs/bash.md](docs/bash.md)
- PDF: [docs/bash.pdf](docs/bash.pdf)
- Diagramas: `diagramas/export/bash-*.svg`, a partir de `diagramas/mermaid/bash/`

```bash
bash scripts/build-bash-pdf.sh
```

Hacen falta Pandoc, Google Chrome, Node, `puppeteer-core` y `@mermaid-js/mermaid-cli`. El script instala las dependencias de Node si faltan.

## Rust

Guía para programar en Rust: fundamentos, ownership, tipos, errores, concurrencia y un laboratorio de 50 prácticas. Incluye diagramas Mermaid en blanco y negro y soluciones de cada práctica.

- Fuente: [docs/rust.md](docs/rust.md)
- PDF: [docs/rust.pdf](docs/rust.pdf)
- Diagramas: `diagramas/export/rust-*.svg`, a partir de `diagramas/mermaid/rust/`

```bash
bash scripts/build-rust-pdf.sh
```

Hacen falta Pandoc, Google Chrome, Node, `puppeteer-core` y `@mermaid-js/mermaid-cli`. El script instala las dependencias de Node si faltan. Para ejecutar las prácticas hace falta Rust estable y Cargo.

## Graphify

Guía para instalar, mantener y usar Graphify con Grok Build: el CLI local y el plugin hospedado. Incluye diagramas Mermaid en blanco y negro.

- Fuente: [docs/graphify.md](docs/graphify.md)
- PDF: [docs/graphify.pdf](docs/graphify.pdf)
- Diagramas: `diagramas/export/graphify-*.svg`, a partir de `diagramas/mermaid/graphify/`

```bash
bash scripts/build-graphify-pdf.sh
```

Hacen falta Pandoc, Google Chrome, Node, `puppeteer-core` y `@mermaid-js/mermaid-cli`. El script instala las dependencias de Node si faltan.

## NGINX en Linux

Guía de uso, configuración, mantenimiento, monitoreo y buenas prácticas de NGINX open source en Linux con systemd.

- Fuente: [docs/nginx-linux.md](docs/nginx-linux.md)
- PDF: [docs/nginx-linux.pdf](docs/nginx-linux.pdf)

```bash
bash scripts/build-nginx-linux-pdf.sh
```

Mismos requisitos que el PDF de servicios en Linux (Pandoc, Chrome, `puppeteer-core`).

## Migración medallón (ADF y Elastic Pool)

Guía de migración de datos por archivo desde un Storage Account de landing, capas Bronze y Silver en ADLS Gen2, y Gold en un elastic pool de Azure SQL Database, orquestado con Azure Data Factory.

- Fuente: [docs/migracion-datos-medallon-adf.md](docs/migracion-datos-medallon-adf.md)
- PDF: [docs/migracion-datos-medallon-adf.pdf](docs/migracion-datos-medallon-adf.pdf)
- Diagrama: [diagramas/export/medallon-adf-sql.svg](diagramas/export/medallon-adf-sql.svg)

```bash
bash scripts/build-migracion-medallon-pdf.sh
```

Mismos requisitos que el PDF de servicios en Linux (Pandoc, Chrome, `puppeteer-core`).

## Modelado de datos (ER y normalización)

Guía de diagrama entidad–relación, modelos conceptual, lógico y físico, normalización 1ª–5ª con ejemplos, e índices con SQL genérico y notas para PostgreSQL y SQL Server.

- Fuente: [docs/modelado-datos-er-normalizacion.md](docs/modelado-datos-er-normalizacion.md)
- PDF: [docs/modelado-datos-er-normalizacion.pdf](docs/modelado-datos-er-normalizacion.pdf)
- Diagramas: [diagramas/export/er-pedidos-conceptual.svg](diagramas/export/er-pedidos-conceptual.svg), [diagramas/export/er-pedidos-logico.svg](diagramas/export/er-pedidos-logico.svg)

```bash
bash scripts/build-modelado-datos-pdf.sh
```

El script regenera los SVG de los diagramas ER y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome y `puppeteer-core`.

## Ollama para VS Code

Guía para dejar el daemon de Ollama en marcha y los modelos disponibles en disco y en memoria, de modo que Visual Studio Code los consuma en local por el puerto 11434. Incluye el servicio con systemd en Linux, la aplicación de bandeja en Windows 11 y una comparativa de RAM y VRAM para modelos Qwen de ejemplo.

- Fuente: [docs/ollama-vscode.md](docs/ollama-vscode.md)
- PDF: [docs/ollama-vscode.pdf](docs/ollama-vscode.pdf)

```bash
bash scripts/build-ollama-vscode-pdf.sh
```

Mismos requisitos que el PDF de servicios en Linux (Pandoc, Chrome, `puppeteer-core`).

## Qwen3.5 9B

Guía de uso y configuración de `qwen3.5:9b` con Ollama: descarga, memoria, ventana de contexto, razonamiento, imágenes y la API local.

- Fuente: [docs/qwen3.5-9b.md](docs/qwen3.5-9b.md)
- PDF: [docs/qwen3.5-9b.pdf](docs/qwen3.5-9b.pdf)

```bash
bash scripts/build-qwen35-9b-pdf.sh
```

Mismos requisitos que el PDF de servicios en Linux (Pandoc, Chrome, `puppeteer-core`).

## Gemma 4 E4B QAT

Guía de uso y configuración de `gemma4:e4b-it-qat` con Ollama: descarga, memoria, ventana de contexto, razonamiento, imágenes, rol `system`, herramientas y la API local.

- Fuente: [docs/gemma4-e4b-it-qat.md](docs/gemma4-e4b-it-qat.md)
- PDF: [docs/gemma4-e4b-it-qat.pdf](docs/gemma4-e4b-it-qat.pdf)

```bash
bash scripts/build-gemma4-e4b-it-qat-pdf.sh
```

Mismos requisitos que el PDF de servicios en Linux (Pandoc, Chrome, `puppeteer-core`).

## Laravel Pulse

Guía de implementación y uso de Laravel Pulse: instalación, autorización, tarjetas, recorders, el servicio systemd de `pulse:check` y un tablero propio para activar, detener y reiniciar ese servicio.

- Fuente: [docs/laravel-pulse.md](docs/laravel-pulse.md)
- PDF: [docs/laravel-pulse.pdf](docs/laravel-pulse.pdf)

```bash
bash scripts/build-laravel-pulse-pdf.sh
```

Mismos requisitos que el PDF de servicios en Linux (Pandoc, Chrome, `puppeteer-core`).

## OLAP, data warehouse y data lake

Guía de OLAP para crear un data warehouse dimensional y un data lake: diferencia con OLTP, esquemas en estrella y en copo de nieve, capas medallón, carga a Gold y consumo analítico.

- Fuente: [docs/olap-warehouse-lake.md](docs/olap-warehouse-lake.md)
- PDF: [docs/olap-warehouse-lake.pdf](docs/olap-warehouse-lake.pdf)
- Diagramas: [diagramas/export/olap-flujo.svg](diagramas/export/olap-flujo.svg), [diagramas/export/olap-estrella.svg](diagramas/export/olap-estrella.svg), [diagramas/export/olap-copo.svg](diagramas/export/olap-copo.svg)

```bash
bash scripts/build-olap-warehouse-lake-pdf.sh
```

El script regenera los SVG y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome y `puppeteer-core`.

## Arquitectura 4+1

Guía para documentar una arquitectura de solución con el modelo 4+1: vista lógica, de proceso, de desarrollo y física, unidas por escenarios. El caso es el canal de Banco Horizonte.

- Fuente: [docs/arquitectura-4-mas-1.md](docs/arquitectura-4-mas-1.md)
- PDF: [docs/arquitectura-4-mas-1.pdf](docs/arquitectura-4-mas-1.pdf)
- Diagramas: [diagramas/export/cuatro-mas-uno.svg](diagramas/export/cuatro-mas-uno.svg), [diagramas/export/cuatro-mas-uno-escenarios.svg](diagramas/export/cuatro-mas-uno-escenarios.svg), [diagramas/export/cuatro-mas-uno-logica.svg](diagramas/export/cuatro-mas-uno-logica.svg), [diagramas/export/cuatro-mas-uno-proceso.svg](diagramas/export/cuatro-mas-uno-proceso.svg), [diagramas/export/cuatro-mas-uno-desarrollo.svg](diagramas/export/cuatro-mas-uno-desarrollo.svg), [diagramas/export/cuatro-mas-uno-fisica.svg](diagramas/export/cuatro-mas-uno-fisica.svg), [diagramas/export/cuatro-mas-uno-secuencia.svg](diagramas/export/cuatro-mas-uno-secuencia.svg)

```bash
bash scripts/build-arquitectura-4-mas-1-pdf.sh
```

El script regenera los SVG y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome y `puppeteer-core`.

## TOGAF

Manual didáctico de TOGAF Standard, 10th Edition: fundamentos, ciclo ADM, artefactos, gobierno e implementación con el canal de Banco Horizonte.

- Fuente: [docs/togaf.md](docs/togaf.md)
- PDF: [docs/togaf.pdf](docs/togaf.pdf)
- Diagramas: [diagramas/export/togaf-adm.svg](diagramas/export/togaf-adm.svg), [diagramas/export/togaf-bdat.svg](diagramas/export/togaf-bdat.svg), [diagramas/export/togaf-gap.svg](diagramas/export/togaf-gap.svg), [diagramas/export/togaf-hoja-ruta.svg](diagramas/export/togaf-hoja-ruta.svg), [diagramas/export/togaf-iteraciones.svg](diagramas/export/togaf-iteraciones.svg), [diagramas/export/togaf-entregables.svg](diagramas/export/togaf-entregables.svg), [diagramas/export/togaf-repositorio.svg](diagramas/export/togaf-repositorio.svg), [diagramas/export/togaf-matriz-gaps.svg](diagramas/export/togaf-matriz-gaps.svg), [diagramas/export/togaf-enfoque-sistemas.svg](diagramas/export/togaf-enfoque-sistemas.svg)

```bash
bash scripts/build-togaf-pdf.sh
```

El script regenera los SVG y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome, `puppeteer-core` y `@mermaid-js/mermaid-cli`.

## BIAN

Manual didáctico de BIAN Service Landscape 14.0: conceptos núcleo, paisaje de servicios, service domains del canal de Banco Horizonte, escenarios y correspondencia con la guía de banca.

- Fuente: [docs/bian.md](docs/bian.md)
- PDF: [docs/bian.pdf](docs/bian.pdf)
- Diagramas: [diagramas/export/bian-paisaje.svg](diagramas/export/bian-paisaje.svg), [diagramas/export/bian-anatomia.svg](diagramas/export/bian-anatomia.svg), [diagramas/export/bian-duenos.svg](diagramas/export/bian-duenos.svg), [diagramas/export/bian-pagos-14.svg](diagramas/export/bian-pagos-14.svg), [diagramas/export/bian-togaf.svg](diagramas/export/bian-togaf.svg), [diagramas/export/bian-login.svg](diagramas/export/bian-login.svg), [diagramas/export/bian-saldo.svg](diagramas/export/bian-saldo.svg), [diagramas/export/bian-interna.svg](diagramas/export/bian-interna.svg), [diagramas/export/bian-pago.svg](diagramas/export/bian-pago.svg), [diagramas/export/bian-capas.svg](diagramas/export/bian-capas.svg), [diagramas/export/bian-ciclo-orden.svg](diagramas/export/bian-ciclo-orden.svg)

```bash
bash scripts/build-bian-pdf.sh
```

El script regenera los SVG y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome, `puppeteer-core` y `@mermaid-js/mermaid-cli`.

## Skills, rules, agentes y MCP

Guía para crear skills y rules, integrar agentes y conectar servidores MCP en un flujo de IA generativa. El caso es Estudio Horizonte: rules de idioma y de fichas, una skill de documentación, un catálogo por MCP y un subagente revisor.

- Fuente: [docs/skills-rules-agentes-mcp.md](docs/skills-rules-agentes-mcp.md)
- PDF: [docs/skills-rules-agentes-mcp.pdf](docs/skills-rules-agentes-mcp.pdf)
- Diagramas: [diagramas/export/agente-capas.svg](diagramas/export/agente-capas.svg), [diagramas/export/agente-secuencia.svg](diagramas/export/agente-secuencia.svg)

```bash
bash scripts/build-skills-rules-agentes-mcp-pdf.sh
```

El script regenera los SVG y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome y `puppeteer-core`.
