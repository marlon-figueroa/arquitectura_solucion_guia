---
name: generar-pdf-guia
description: >-
  Genera guías didácticas en Markdown y su PDF con el mismo circuito que la guía
  de arquitectura de banca digital: portada, índice con número de página, A4,
  Pandoc, Chrome y puppeteer-core. Usar cuando se pida crear, editar o regenerar
  un PDF de docs/, una guía nueva, la portada, el índice, o el PDF de
  guia-arquitectura-banca-digital.
---

# Generar el PDF de una guía

La fuente es el Markdown en `docs/`. El HTML y el PDF se regeneran. No se editan a mano.

El par de referencia es [docs/guia-arquitectura-banca-digital.md](../../../docs/guia-arquitectura-banca-digital.md) y [docs/guia-arquitectura-banca-digital.pdf](../../../docs/guia-arquitectura-banca-digital.pdf). La plantilla de portada, las figuras y el alta de un documento nuevo están en [reference.md](reference.md).

## Circuito

`scripts/lib/common.sh` hace siempre lo mismo:

1. Pandoc convierte el Markdown a HTML autónomo, con `docs/guia.css` incrustado e índice.
2. Si el script pasa una clase, se añade al `<body>`.
3. `scripts/print-pdf.mjs` imprime con Google Chrome: mueve la portada delante del índice, numera el índice en dos pasadas y escribe el PDF.

La guía de banca usa el `@page` por defecto de `guia.css` (pie «Guía de arquitectura · Banco Horizonte · ejemplo didáctico»), sin clase en el `body`, y profundidad de índice 3. Las demás guías llevan su clase `doc-*` y su `@page`.

## Regenerar

Desde la raíz del repositorio:

| Documento | Comando |
| --- | --- |
| Banca digital | `bash scripts/build-pdf.sh` |
| Otra guía | el `scripts/build-*-pdf.sh` de esa guía, o el script `pdf:*` de `package.json` |

`build-pdf.sh` también regenera los SVG de PlantUML y, si está draw.io, el PNG de la topología. Las guías sin diagramas solo necesitan Pandoc, Chrome y `puppeteer-core`. `common.sh` instala `puppeteer-core` con `npm install` si falta.

Requisitos de la guía de banca: Java, Graphviz (`dot`), Pandoc, Google Chrome y `pdftotext` (Poppler). Chrome se busca en `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`.

## Escribir o editar la fuente

- El archivo empieza con `lang: es`. El texto visible va en español.
- Justo después va el `<section class="portada">`. Luego el `#` del título y las secciones `##`.
- La portada no lleva pie ni número. El índice sale en la página siguiente, con puntos y el número de página en morado.
- Una sección que no debe entrar al índice lleva `{.unlisted}`.
- Las notas de regeneración van dentro de `::: {.fuera-del-pdf}`: se ven en el Markdown y no salen en el PDF.
- Una figura ancha va en `<figure class="apaisada">` y ocupa una página horizontal. Una figura normal va en `<figure>`.
- Las tablas usan el borde de `guia.css`: trazo de 1 pt y ancho `calc(100% - 1pt)`, para que el borde derecho no se recorte al imprimir.
- Los bloques de código de la guía de Ollama van a 7 pt y en negrita. En las demás guías el código sigue la regla general de `code`.

Al cambiar el Markdown, regenera el PDF con el script de esa guía. Al cambiar `guia.css`, regenera cada PDF cuyo aspecto deba actualizarse.

## Comprobar

1. El script termina con `PDF listo:`.
2. `pdfinfo` muestra A4. La primera página es la portada, sin pie. La segunda es el índice y cada entrada tiene número de página.
3. En el PDF, el borde derecho de las tablas se ve del mismo grosor que los demás.
4. Si el índice sale sin números, falta `pdftotext` en el `PATH`. El script lo avisa y deja el PDF sin esa numeración.

## Documento nuevo

Sigue [reference.md](reference.md): Markdown con portada, clase `doc-*`, `@page` con el pie, script que llama a `render_markdown_pdf`, entrada en `package.json` y sección en el README. La profundidad del índice es 2, salvo que el documento tenga un tercer nivel que deba listarse, como la guía de banca.
