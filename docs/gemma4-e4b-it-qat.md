---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Ollama · Gemma 4</p>
<p class="portada-titulo">Uso de<br>gemma4:e4b-it-qat</p>
<p class="portada-caso">Modelo E4B con cuantización QAT</p>
<div class="portada-capas">
<p><span>Disco</span>Unos 6,1 GB</p>
<p><span>Contexto</span>Hasta 128K</p>
<p><span>Entrada</span>Texto e imagen</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo descargar, configurar y usar gemma4:e4b-it-qat con Ollama: memoria, ventana de contexto, razonamiento, imágenes, rol system y la API en localhost.</p>
<ul class="portada-lista">
<li>Qué es el tag E4B y qué ocupa</li>
<li>Parámetros de muestreo y de contexto</li>
<li>Chat, imagen, herramientas y OpenAI-compatible</li>
</ul>
<p class="portada-nota">Documento didáctico. Los tamaños son los que publica la biblioteca de Ollama; confírmalos con ollama show tras el pull. Hace falta Ollama 0.30.5 o superior.</p>
</div>
</section>

# Uso de gemma4:e4b-it-qat

**gemma4:e4b-it-qat** es el artefacto *instruction-tuned* y **QAT** (entrenado con cuantización en mente) del tamaño **E4B** de la familia Gemma 4, servido en local por Ollama. Acepta texto e imagen y responde en texto. Soporta razonamiento configurable, mensajes de rol `system` y llamadas a herramientas.

Este texto cubre el uso de ese tag: descarga, memoria, ventana, muestreo, razonamiento, imagen y la API en `127.0.0.1:11434`. La instalación del daemon, el servicio y el editor están en la guía de Ollama para VS Code. Quedan fuera el entrenamiento, los tamaños 12B en adelante y el despliegue fuera de Ollama.

## Qué es este modelo

La ficha de Ollama publica **E4B** («effective 4B»): unos **4,5 mil millones de parámetros activos** por token (unos 8 mil millones contando embeddings), pensado para portátiles y puestos con poca VRAM. El tag `gemma4:e4b-it-qat` fija la variante **QAT** en lugar del `q4_K_M` por defecto de `gemma4:e4b` y `gemma4:latest`.

| Dato | Valor publicado |
| --- | --- |
| Tag | `gemma4:e4b-it-qat`. |
| Relación con otros nombres | `gemma4:e4b`, `gemma4` y `gemma4:latest` apuntan al E4B con cuantización explícita `q4_K_M`, no al QAT. |
| Disco del tag | **6,1 GB** (modelo de texto más proyector de visión). |
| `gemma4:e4b-it-q4_K_M` | 6,6 GB. Misma familia, cuantización clásica de 4 bits. |
| `gemma4:e4b-it-q8_0` | 9,0 GB. Más precisión y más memoria. |
| `gemma4:e4b-it-bf16` | 16 GB. |
| `gemma4:e4b-mlx` | 9,5 GB. Variante MLX para Apple Silicon. |
| Ventana del modelo | 128K tokens (131 072). Ollama reserva 4096 si nadie pide más. |
| Capacidades en biblioteca | Texto, imagen, razonamiento (*thinking*) y herramientas. |
| Ollama mínimo | **0.30.5** (lo exige el manifiesto del artefacto). |
| Licencia | Gemma Terms of Use (Google). El pull incluye el texto de licencia. |

**QAT** frente a **Q4_K_M**: el QAT suele conservar mejor la calidad que una cuantización aplicada después del entrenamiento, con un archivo algo más pequeño que el `q4_K_M` del mismo tamaño (aquí, ~6,1 GB frente a 6,6 GB).

`ollama show gemma4:e4b-it-qat` confirma arquitectura, cuantización, ventana y el objeto `thinking` (valores admitidos y valor por defecto). Ese dato manda sobre esta tabla si la biblioteca cambia el artefacto.

## Qué hace falta en la máquina

Hace falta **Ollama 0.30.5 o más reciente**, el daemon escuchando en `127.0.0.1:11434`, y sitio en disco para el tag. El peso de **6,1 GB** es el mínimo de memoria para cargarlo. Encima va la caché de la ventana que se reserve.

| Recurso | Para qué |
| --- | --- |
| Unos 8 GB libres en disco | El tag de 6,1 GB y un margen. Las variantes `q8_0` o `bf16` piden más. |
| Unos 8 GB de VRAM | El QAT cabe entero con una ventana corta en muchas GPUs de consumo. La caché de una ventana larga empuja capas a RAM o CPU. |
| 16 GB de RAM, o memoria unificada | Sitio si el modelo se reparte o va por CPU, más sistema y editor. |
| 32 GB de RAM | Permite subir `num_ctx` por encima de 8K–16K sin partir el modelo de inmediato. |

En un puesto con **8 GB de VRAM y 32 GB de RAM**, este tag es comparable a `qwen3.5:9b`: el archivo entra en la GPU con `num_ctx` modesto; para 128K reales hace falta mucha más caché KV de la que cabe en 8 GB. Parte de **8192** u **8192–16384**, mira `ollama ps` y sube solo si la columna de procesador sigue en `100% GPU`.

En Mac con memoria unificada, los 6,1 GB salen del mismo depósito que el sistema. Un equipo de 16 GB puede cargarlo y deja poco margen si la ventana o una imagen grande crecen.

Opcional, para alargar contexto en GPU justa:

- `OLLAMA_FLASH_ATTENTION=1`
- `OLLAMA_KV_CACHE_TYPE=q8_0` (menos VRAM en la caché, impacto leve en calidad)

## Descargar y comprobar

El daemon tiene que estar activo antes del pull. En Linux, `systemctl status ollama`. En macOS y en Windows 11, el icono de la bandeja.

```bash
ollama pull gemma4:e4b-it-qat
ollama list
ollama show gemma4:e4b-it-qat
```

`ollama list` debe mostrar `gemma4:e4b-it-qat` y un tamaño cercano a **6,1 GB**. Si el nombre no aparece, el editor y la API responden que el modelo no está. Para el E4B en `q4_K_M` sin QAT: `ollama pull gemma4:e4b-it-q4_K_M` (6,6 GB).

Comprueba capacidades y razonamiento:

```bash
curl -sf http://127.0.0.1:11434/api/show \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma4:e4b-it-qat"}' | jq '.capabilities, .thinking'
```

Para dejarlo cargado y ver dónde quedó:

```bash
curl -sf http://127.0.0.1:11434/api/generate \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma4:e4b-it-qat","keep_alive":"30m","stream":false}'
ollama ps
```

En PowerShell el ejecutable es `curl.exe`. `curl` a secas llama a `Invoke-WebRequest`.

## Uso en la terminal

```bash
ollama run gemma4:e4b-it-qat
```

La sesión abre un chat. El razonamiento depende del valor por defecto que declare `ollama show` en `thinking.default`; puedes pedir respuesta directa en la API con `"think": false` (véase más abajo). `/bye` cierra la sesión. El modelo sigue en memoria el tiempo de `keep_alive`, cinco minutos si no se cambió.

Una pregunta suelta, sin quedarse en la sesión:

```bash
ollama run gemma4:e4b-it-qat "Resume en tres frases qué es una cola de mensajes."
```

Una imagen se pasa por la ruta del archivo. Gemma 4 rinde mejor si el contenido visual va **antes** del texto en el prompt:

```bash
ollama run gemma4:e4b-it-qat ./captura.png "Qué error muestra esta captura?"
```

## Configuración requerida

Hay cuatro ajustes que cambian el resultado. Los tres primeros viven en el modelo o en la petición. El cuarto es la memoria de la máquina.

| Ajuste | Dónde | Valor de partida |
| --- | --- | --- |
| Nombre | Toda petición | `gemma4:e4b-it-qat`, igual que en `ollama list`. |
| Ventana | `PARAMETER num_ctx` o `options.num_ctx` | 8192 en un puesto con 8 GB de VRAM. Súbela solo si `ollama ps` sigue en GPU. |
| Razonamiento | Campo `think` en la raíz de la petición | Confirma el default con `ollama show`. `false` pide respuesta sin traza; `true` la incluye. |
| Muestreo | Parámetros del tag o `options` | Los del tag: temperatura **1**, `top_p` **0,95**, `top_k` **64**. |

Gemma 4 admite mensajes de rol **`system`** de forma nativa (a diferencia de familias que solo usan un prefijo en el primer turno). En la API, incluye un mensaje `{"role":"system","content":"..."}` antes del usuario.

Un alias fija la ventana y el muestreo para que el editor pida siempre el mismo nombre. `Modelfile`:

```text
FROM gemma4:e4b-it-qat
PARAMETER num_ctx 8192
PARAMETER temperature 1
PARAMETER top_p 0.95
PARAMETER top_k 64
```

```bash
ollama create gemma-local -f Modelfile
ollama list
```

A partir de ahí las peticiones usan `gemma-local`. Si cambia el tag de origen, edita el `FROM` y vuelve a crear el alias.

`num_ctx` de 8192 es una ventana de trabajo en GPU justa. No es el máximo del modelo (128K). Para un documento largo, sube el valor, recrea el alias y mira `ollama ps`.

### Muestreo

Google publica para Gemma 4 un juego único de referencia. Ollama acepta los mismos nombres dentro de `options`.

| Uso | Temperatura | top_p | top_k |
| --- | --- | --- | --- |
| General (alineado con la ficha) | 1,0 | 0,95 | 64 |
| Código o respuesta más determinista | 0,6–0,7 | 0,95 | 64 |

El tag que publica Ollama para `e4b-it-qat` ya trae temperatura 1, `top_p` 0,95 y `top_k` 64. Para tareas de extracción o clasificación con `think: false`, bajar temperatura a 0,7 suele bastar.

En una petición, `options` pisa el parámetro del modelo solo en esa llamada:

```bash
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma-local","stream":false,"think":false,"messages":[{"role":"user","content":"Di hola en una línea."}],"options":{"temperature":0.7,"top_p":0.95,"top_k":64}}'
```

## Razonamiento

Gemma 4 es un modelo **thinking**: el rastro puede salir aparte de la respuesta. Ollama traduce eso con el campo **`think`** en la raíz de `/api/chat` y `/api/generate`, al mismo nivel que `model`. Dentro de `options` no sirve.

Los valores habituales son `true` y `false`. El valor por defecto si omites `think` lo define el modelo; **`ollama show gemma4:e4b-it-qat`** lista `thinking.values` y `thinking.default`.

```bash
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma4:e4b-it-qat","stream":false,"think":false,"messages":[{"role":"user","content":"Di hola en una línea."}]}'
```

Con `"think": true` la respuesta trae `message.thinking` y `message.content`. Con `"think": false`, el contenido es la respuesta final. `"stream": false` devuelve un solo JSON, cómodo para comprobar.

En conversaciones de varios turnos, el historial que reenvías al modelo debe llevar **solo la respuesta final** del asistente, no el bloque de pensamiento de turnos anteriores.

El razonamiento gasta tokens y tiempo. Para clasificar, extraer un dato o contestar en una línea, `think: false` deja el presupuesto para la respuesta. Para código o varios pasos, activa el razonamiento y sube `num_predict` si la respuesta se corta.

## Imágenes

El tag acepta imagen y texto. En la API nativa la imagen va en el mensaje, en base64, dentro de `images`. El CLI de Ollama acepta la ruta del archivo; la API HTTP pide el contenido codificado.

```bash
IMG=$(base64 < captura.png | tr -d '\n')
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d "{\"model\":\"gemma4:e4b-it-qat\",\"stream\":false,\"think\":false,\"messages\":[{\"role\":\"user\",\"content\":\"Qué se ve en esta imagen?\",\"images\":[\"$IMG\"]}]}"
```

En macOS, `base64 < captura.png | tr -d '\n'` vale también en Linux. Una imagen grande ocupa contexto: los tokens visuales se suman a los del texto. Si la petición falla por memoria, baja `num_ctx` o reduce la resolución de la imagen.

Gemma 4 permite presupuestos de tokens visuales (70, 140, 280, 560, 1120) en implementaciones que lo expongan; en el uso habitual con Ollama basta con no enviar capturas enormes sin necesidad.

## API y editor

La base nativa es `http://127.0.0.1:11434`. La compatible con OpenAI es `http://127.0.0.1:11434/v1`. El nombre del modelo en ambas es `gemma4:e4b-it-qat` o el alias `gemma-local`.

```bash
curl -s http://127.0.0.1:11434/api/tags
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma4:e4b-it-qat","stream":false,"think":false,"messages":[{"role":"system","content":"Respondes en español, en frases cortas."},{"role":"user","content":"Hola"}]}'
```

`/api/tags` tiene que listar el tag antes de la segunda llamada.

En el endpoint **OpenAI-compatible**, el campo `think` **no** se interpreta. Para apagar el razonamiento usa `reasoning_effort: "none"` (o `reasoning: {"effort":"none"}` según el cliente).

```bash
curl -s http://127.0.0.1:11434/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma4:e4b-it-qat","reasoning_effort":"none","messages":[{"role":"user","content":"Nombra tres colores primarios."}]}'
```

En VS Code, con la extensión Ollama, el tag aparece en el selector del chat después de `ollama pull` y de **Ollama: Refresh Models**. El nombre tiene que coincidir con `ollama list`. Continue usa el mismo nombre en `model` y `apiBase` `http://127.0.0.1:11434`. Si el cliente pide una ventana mayor que la memoria, baja `contextLength` en ese cliente o `num_ctx` en el alias.

Las herramientas se envían en el campo `tools` de `/api/chat`, con el esquema de la función. El modelo devuelve `tool_calls` cuando decide usar una. El cliente ejecuta la función y manda el resultado en un mensaje de rol `tool`. Un cliente que no reenvía ese resultado deja la conversación a medias.

## Cuando no responde

| Síntoma | Qué mirar |
| --- | --- |
| `connection refused` | El daemon está parado. Arranca Ollama y repite `curl` a `/api/tags`. |
| `model not found` | El nombre no coincide con `ollama list`. Haz `pull` de `gemma4:e4b-it-qat` o usa el alias que creaste. |
| Error de versión o familia desconocida | Ollama anterior a 0.30.5. Actualiza Ollama y repite el pull. |
| La respuesta llega vacía y hubo razonamiento | `think` fue dentro de `options`, o `num_predict` se agotó pensando. Pon `think` en la raíz y sube el tope, o apaga el razonamiento. |
| Sigue razonando en un cliente OpenAI | Falta `reasoning_effort: "none"`; `think: false` en `/v1` no tiene efecto. |
| Error de memoria | La ventana no cabe con el peso. Baja `num_ctx` y mira `ollama ps`. |
| `ollama ps` muestra CPU o un reparto | El modelo no cupo entero en la GPU. Baja la ventana o cierra el otro modelo cargado. |
| La imagen no se comenta | El mensaje no llevó `images`, o el base64 incluye saltos de línea. |
| La primera respuesta tarda | El modelo estaba frío. La siguiente, dentro de `keep_alive`, ya lo encuentra cargado. |

## Ejemplo reunido

Puesto con Ollama ya instalado (0.30.5+). Se descarga el tag, se fija un alias de 8K con respuestas cortas sin razonamiento, y se comprueba por la API.

```bash
ollama pull gemma4:e4b-it-qat
ollama show gemma4:e4b-it-qat
```

`Modelfile`:

```text
FROM gemma4:e4b-it-qat
PARAMETER num_ctx 8192
PARAMETER temperature 0.7
PARAMETER top_p 0.95
PARAMETER top_k 64
```

```bash
ollama create gemma-local -f Modelfile
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemma-local","stream":false,"think":false,"messages":[{"role":"user","content":"Explica en dos frases qué hace keep_alive."}]}'
ollama ps
```

La respuesta trae `message.content`. `ollama ps` muestra `gemma-local` y si quedó en GPU. En el editor se elige `gemma-local` o `gemma4:e4b-it-qat`. Para una tarea de código con razonamiento, usa `"think": true` (o omítelo según el default del show) y temperatura algo más baja si hace falta.

## Glosario

| Término | En este documento |
| --- | --- |
| Tag | Nombre descargable. Aquí, `gemma4:e4b-it-qat`. |
| E4B | Tamaño «effective 4B» de Gemma 4, orientado a borde y portátiles. |
| QAT | Cuantización entrenada con conciencia de precisión reducida; tag más liviano que el `q4_K_M` del mismo E4B. |
| `num_ctx` | Tokens de contexto que Ollama reserva en esa carga. |
| `think` | Campo de la petición nativa. `false` pide la respuesta sin el trazo de razonamiento. |
| `reasoning_effort` | En `/v1/chat/completions`, `"none"` equivale a desactivar thinking. |
| Alias | Nombre local, `gemma-local`, creado con un Modelfile. |
| Proyector | Pieza de visión (`mmproj`) que acompaña al modelo de texto en este tag. |
| `keep_alive` | Tiempo que el modelo sigue cargado tras la última petición. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-gemma4-e4b-it-qat-pdf.sh
```

Hacen falta Pandoc, Google Chrome y `puppeteer-core`. El PDF queda en `docs/gemma4-e4b-it-qat.pdf`.

:::