# Referencia del PDF de las guías

## Portada

Copia la estructura de la guía de banca. Cambia el texto, no las clases. `portada-capas` es opcional: tres líneas cortas, como en NGINX y en Ollama.

```html
<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Tema · subtítulo</p>
<p class="portada-titulo">Título de la guía</p>
<p class="portada-caso">Caso o alcance</p>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Una o dos frases con lo que cubre el documento.</p>
<ul class="portada-lista">
<li>Primer bloque</li>
<li>Segundo bloque</li>
<li>Tercer bloque</li>
</ul>
<p class="portada-nota">Documento didáctico. Los nombres de ejemplo no corresponden a un sistema real.</p>
</div>
</section>
```

El título largo puede partirse con `<br>`. El CSS de `.portada` ocupa una hoja A4 completa y fuerza el salto después.

## Figuras

Rutas relativas a `docs/`. Los SVG de PlantUML y los PNG de draw.io viven en `diagramas/export/`.

```html
<figure class="apaisada">
<img src="../diagramas/export/contexto.svg" alt="Vista de contexto">
<figcaption>Figura 1. Vista de contexto.</figcaption>
</figure>
```

En la guía de banca, `figure.apaisada` usa `@page apaisada` (A4 horizontal) con el mismo pie que el resto del documento. Modelado y migración tienen su propio `@page` horizontal. Una guía nueva con figuras anchas necesita ese `@page` y la regla `body.doc-… figure.apaisada`.

PlantUML se renderiza con `render_plantuml` de `scripts/lib/common.sh`: el `.puml` está en `diagramas/uml` y el SVG sale en `diagramas/export`.

## Índice y numeración

Pandoc genera `#TOC`. `print-pdf.mjs` hace dos impresiones:

1. Inserta en cada título una marca `【n】` invisible en el PDF final.
2. Lee el borrador con `pdftotext` y anota en qué página cayó cada marca.
3. Quita las marcas, escribe el número junto a cada enlace y vuelve a imprimir.

Por eso el índice de la guía de banca muestra el número de página. La profundidad la pasa el script: 3 en `build-pdf.sh`, 2 en las demás guías.

## Alta de una guía

1. `docs/<nombre>.md` con portada y el contenido.
2. En `docs/guia.css`, un `@page <nombre>` con el pie a la izquierda y `página / total` a la derecha, y `body.doc-<nombre> { page: <nombre>; }`.
3. `scripts/build-<nombre>-pdf.sh`, ejecutable, que llame a `render_markdown_pdf` con el Markdown, el HTML, el PDF y la clase `doc-<nombre>`.
4. Un script `pdf:<nombre>` en `package.json`.
5. Una sección en el README con la fuente, el PDF y el comando.

Llamada, con los nombres dentro de `docs/`:

```bash
render_markdown_pdf \
  nombre.md \
  nombre.html \
  nombre.pdf \
  doc-nombre
```

La guía de banca es la excepción: HTML `guia.html`, PDF `guia-arquitectura-banca-digital.pdf`, clase vacía y profundidad 3.

## Qué no hacer

- No editar el HTML ni el PDF para corregir el texto. Se corrige el Markdown y se vuelve a ejecutar el script.
- No quitar `--embed-resources`: el PDF se imprime desde un archivo local y el CSS tiene que ir dentro del HTML.
- No cambiar la ruta de Chrome en `scripts/print-pdf.mjs` salvo que la máquina no tenga Chrome en esa ruta. El script se detiene si no la encuentra.
