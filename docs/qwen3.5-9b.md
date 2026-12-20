---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Ollama · Qwen3.5</p>
<p class="portada-titulo">Uso de<br>qwen3.5:9b</p>
<p class="portada-caso">Modelo local de 9B</p>
<div class="portada-capas">
<p><span>Disco</span>Unos 6,6 GB</p>
<p><span>Contexto</span>Hasta 256K</p>
<p><span>Entrada</span>Texto e imagen</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo descargar, configurar y usar qwen3.5:9b con Ollama: memoria, ventana de contexto, razonamiento, imágenes y la API en localhost.</p>
<ul class="portada-lista">
<li>Qué es el tag y qué ocupa</li>
<li>Parámetros de muestreo y de contexto</li>
<li>Chat, imagen y llamada a herramientas</li>
</ul>
<p class="portada-nota">Documento didáctico. Los tamaños son los que publica la biblioteca de Ollama; confírmalos con ollama show tras el pull.</p>
</div>
</section>

# Uso de qwen3.5:9b

**qwen3.5:9b** es el modelo de unos 9 mil millones de parámetros de la familia Qwen3.5, servido en local por Ollama. Acepta texto e imagen y responde en texto. Por defecto razona antes de contestar.

Este texto cubre el uso de ese tag: descarga, memoria, ventana, muestreo, razonamiento, imagen y la API en `127.0.0.1:11434`. La instalación del daemon, el servicio y el editor están en la guía de Ollama para VS Code. Quedan fuera el entrenamiento, los modelos de 27B en adelante y el despliegue con vLLM o SGLang.

## Qué es este modelo

La ficha de Ollama publica el tag `qwen3.5:9b` como el de la familia, con ventana de 256K tokens y entrada de texto e imagen. El archivo por defecto que se inspecciona en la biblioteca es Q4_K_M: el modelo de texto tiene 8,95 mil millones de parámetros y el proyector de visión, 456 millones. La licencia es Apache 2.0.

| Dato | Valor publicado |
| --- | --- |
| Tag | `qwen3.5:9b`. `qwen3.5` y `qwen3.5:latest` apuntan a este tamaño. |
| Disco del tag | Entre 6,6 GB y 7,6 GB, según el artefacto que baje la máquina. |
| `qwen3.5:9b-q4_K_M` | 6,6 GB. Es el nombre explícito de la cuantización de 4 bits. |
| `qwen3.5:9b-q8_0` | 10 GB. Más precisión y más memoria. |
| `qwen3.5:9b-bf16` | 19 GB. |
| `qwen3.5:9b-mlx` | 8,9 GB. Variante para Apple Silicon. |
| Ventana del modelo | 256K tokens (262 144). Ollama reserva 4096 si nadie pide más. |
| Capacidades | Texto, imagen, razonamiento y herramientas. |

`ollama show qwen3.5:9b` confirma la arquitectura, la cuantización y la ventana del archivo que quedó en disco. Ese dato manda sobre esta tabla si la biblioteca cambia el artefacto.

## Qué hace falta en la máquina

Hace falta Ollama en marcha, escuchando en `127.0.0.1:11434`, y sitio en disco para el tag. El peso del archivo de 6,6 GB es el mínimo de memoria para cargarlo. Encima va la caché de la ventana que se reserve.

| Recurso | Para qué |
| --- | --- |
| Unos 8 GB libres en disco | El tag de 6,6 GB y un margen. El de 10 GB o el MLX piden más. |
| Unos 8 GB de VRAM | El archivo de 6,6 GB cabe con una ventana corta. La caché de una ventana larga lo saca de la GPU. |
| 16 GB de RAM, o de memoria unificada | Sitio para el modelo si va por CPU, o en un Mac, y para el sistema y el editor. |
| 32 GB o más | Permite subir la ventana por encima de 8K sin partir el modelo enseguida. |

La ficha de Qwen recomienda mantener al menos 128K de contexto para conservar el razonamiento, y bajar la ventana si aparece un error de memoria. Esas dos cifras chocan en un puesto pequeño: 128K de caché no cabe junto a 6,6 GB en una GPU de 8 GB. En esa máquina se usa la ventana que `ollama ps` deje en `100% GPU`, y se acepta un razonamiento más corto. `ollama ps` es la medida: la columna de procesador dice si el modelo quedó entero en la GPU.

En un Mac la memoria es unificada. Los 6,6 GB salen del mismo depósito que usa el sistema. Un equipo de 16 GB puede cargarlo y deja poco margen si la ventana crece.

## Descargar y comprobar

El daemon tiene que estar activo antes del pull. En Linux, `systemctl status ollama`. En macOS y en Windows 11, el icono de la bandeja.

```bash
ollama pull qwen3.5:9b
ollama list
ollama show qwen3.5:9b
```

`ollama list` debe mostrar `qwen3.5:9b` y un tamaño cercano a 6,6 GB o a 7,6 GB. Si el nombre no aparece, el editor y la API responden que el modelo no está. `qwen3.5:9b-q8_0` es otro tag: hay que pedirlo por su nombre y ocupa 10 GB.

Para dejarlo cargado y ver dónde quedó:

```bash
curl -sf http://127.0.0.1:11434/api/generate \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3.5:9b","keep_alive":"30m","stream":false}'
ollama ps
```

En PowerShell el ejecutable es `curl.exe`. `curl` a secas llama a `Invoke-WebRequest`.

## Uso en la terminal

```bash
ollama run qwen3.5:9b
```

La sesión abre un chat. El modelo piensa por defecto: primero sale el razonamiento y después la respuesta. `/bye` cierra la sesión. El modelo sigue en memoria el tiempo de `keep_alive`, cinco minutos si no se cambió.

Una pregunta suelta, sin quedarse en la sesión:

```bash
ollama run qwen3.5:9b "Resume en tres frases qué es una cola de mensajes."
```

Una imagen se pasa por la ruta del archivo, en la misma orden:

```bash
ollama run qwen3.5:9b ./captura.png "Qué error muestra esta captura?"
```

## Configuración requerida

Hay cuatro ajustes que cambian el resultado. Los tres primeros viven en el modelo o en la petición. El cuarto es la memoria de la máquina.

| Ajuste | Dónde | Valor de partida |
| --- | --- | --- |
| Nombre | Toda petición | `qwen3.5:9b`, igual que en `ollama list`. |
| Ventana | `PARAMETER num_ctx` o `options.num_ctx` | 8192 en un puesto justo. Súbela solo si `ollama ps` sigue en GPU. |
| Razonamiento | Campo `think` de la petición | El modelo piensa si no se dice nada. `false` pide la respuesta directa. |
| Muestreo | Parámetros del tag o `options` | Los del tag: temperatura 1, `top_p` 0,95, `top_k` 20, `presence_penalty` 1,5. |

Un alias fija la ventana y el muestreo para que el editor pida siempre el mismo nombre. `Modelfile`:

```text
FROM qwen3.5:9b
PARAMETER num_ctx 8192
PARAMETER temperature 1
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER presence_penalty 1.5
```

```bash
ollama create qwen-local -f Modelfile
ollama list
```

A partir de ahí las peticiones usan `qwen-local`. Si mañana cambia el tag de origen, se edita el `FROM` y se vuelve a crear el alias. El nombre que pide el cliente sigue igual.

`num_ctx` de 8192 es una ventana de trabajo para un puesto con poca memoria. No es el máximo del modelo. Para un documento largo se sube, se vuelve a crear el alias y se mira `ollama ps`. Si el procesador pasa a CPU o a un reparto, la ventana bajó de lo que la memoria aguanta, o hay que aceptar la respuesta más lenta.

### Muestreo

La ficha de Qwen3.5 recomienda estos juegos. Ollama acepta los mismos nombres dentro de `options`, salvo `repetition_penalty`, que en Ollama se llama `repeat_penalty`.

| Uso | Temperatura | top_p | top_k | presence_penalty |
| --- | --- | --- | --- | --- |
| Razonando, tarea general | 1,0 | 0,95 | 20 | 1,5 |
| Razonando, código preciso | 0,6 | 0,95 | 20 | 0 |
| Sin razonar, tarea general | 0,7 | 0,8 | 20 | 1,5 |
| Sin razonar, tarea de razonamiento | 1,0 | 0,95 | 20 | 1,5 |

`min_p` queda en 0 y `repeat_penalty` en 1. El tag que publica Ollama ya trae el primer juego, el de razonamiento general. Para código, la temperatura 0,6 y `presence_penalty` 0 reducen la divagación. Para una respuesta directa se apaga el razonamiento y se usa el tercer juego.

En una petición, `options` pisa el parámetro del modelo solo en esa llamada:

```bash
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen-local","stream":false,"think":false,"messages":[{"role":"user","content":"Di hola en una línea."}],"options":{"temperature":0.7,"top_p":0.8,"top_k":20}}'
```

## Razonamiento

Qwen3.5 piensa por defecto. El rastro sale aparte de la respuesta. Qwen indica que esta familia no admite el interruptor de Qwen3, `/think` y `/nothink`. El control es el campo `think`.

`think` va en la raíz de la petición, al mismo nivel que `model`. Dentro de `options` se ignora. Con un tope corto de tokens, el razonamiento puede consumir el tope y dejar la respuesta vacía.

```bash
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3.5:9b","stream":false,"think":false,"messages":[{"role":"user","content":"Di hola en una línea."}]}'
```

Con `"think": true` la respuesta trae `message.thinking` y `message.content`. Con `"think": false`, el contenido es la respuesta. `"stream": false` devuelve un solo JSON, cómodo para comprobar.

El razonamiento gasta tokens y tiempo. Para clasificar, extraer un dato o contestar en una línea, `think` en `false` deja el presupuesto de tokens para la respuesta. Para un problema de código o de varios pasos, se deja el razonamiento y se sube el tope de generación con `num_predict` si la respuesta se corta.

## Imágenes

El tag acepta imagen y texto. En la API nativa la imagen va en el mensaje, en base64, dentro de `images`. El SDK de Ollama acepta la ruta del archivo; la API HTTP pide el contenido codificado.

```bash
IMG=$(base64 < captura.png | tr -d '\n')
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d "{\"model\":\"qwen3.5:9b\",\"stream\":false,\"think\":false,\"messages\":[{\"role\":\"user\",\"content\":\"Qué se ve en esta imagen?\",\"images\":[\"$IMG\"]}]}"
```

En macOS, `base64` no parte las líneas igual que en Linux. `base64 < captura.png | tr -d '\n'` vale en los dos. Una imagen grande ocupa contexto: los tokens de la imagen se suman a los del texto. Si la petición falla por memoria, se baja `num_ctx` o se reduce la imagen antes de enviarla.

## API y editor

La base nativa es `http://127.0.0.1:11434`. La compatible con OpenAI es `http://127.0.0.1:11434/v1`. El nombre del modelo en las dos es `qwen3.5:9b` o el alias `qwen-local`.

```bash
curl -s http://127.0.0.1:11434/api/tags
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3.5:9b","stream":false,"messages":[{"role":"user","content":"Hola"}]}'
```

`/api/tags` tiene que listar el tag antes de la segunda llamada. El chat devuelve `message.content` y, si razonó, `message.thinking`.

En VS Code, con la extensión Ollama, el tag aparece en el selector del chat después de `ollama pull` y de **Ollama: Refresh Models**. El nombre tiene que coincidir con `ollama list`. Continue usa el mismo nombre en `model` y `apiBase` `http://127.0.0.1:11434`. Si el cliente pide una ventana mayor que la memoria, se baja `contextLength` en ese cliente o `num_ctx` en el alias.

Las herramientas se envían en el campo `tools` de `/api/chat`, con el esquema de la función. El modelo devuelve `tool_calls` cuando decide usar una. El cliente ejecuta la función y manda el resultado en un mensaje de rol `tool`. Un cliente que no reenvía ese resultado deja la conversación a medias.

## Cuando no responde

| Síntoma | Qué mirar |
| --- | --- |
| `connection refused` | El daemon está parado. Arranca Ollama y repite `curl` a `/api/tags`. |
| `model not found` | El nombre no coincide con `ollama list`. Haz `pull` de `qwen3.5:9b` o usa el alias que creaste. |
| La respuesta llega vacía y hubo razonamiento | `think` fue dentro de `options`, o `num_predict` se agotó pensando. Pon `think` en la raíz y sube el tope, o apaga el razonamiento. |
| Error de memoria | La ventana no cabe con el peso. Baja `num_ctx` y mira `ollama ps`. |
| `ollama ps` muestra CPU o un reparto | El modelo no cupo entero en la GPU. Baja la ventana o cierra el otro modelo cargado. |
| La imagen no se comenta | El mensaje no llevó `images`, o el base64 incluye saltos de línea. |
| La primera respuesta tarda | El modelo estaba frío. La siguiente, dentro de `keep_alive`, ya lo encuentra cargado. |

## Ejemplo reunido

Puesto con Ollama ya instalado. Se descarga el tag, se fija un alias de 8K sin depender del razonamiento para las respuestas cortas, y se comprueba por la API.

```bash
ollama pull qwen3.5:9b
ollama show qwen3.5:9b
```

`Modelfile`:

```text
FROM qwen3.5:9b
PARAMETER num_ctx 8192
PARAMETER temperature 0.7
PARAMETER top_p 0.8
PARAMETER top_k 20
PARAMETER presence_penalty 1.5
```

```bash
ollama create qwen-local -f Modelfile
curl -s http://127.0.0.1:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen-local","stream":false,"think":false,"messages":[{"role":"user","content":"Explica en dos frases qué hace keep_alive."}]}'
ollama ps
```

La respuesta trae `message.content`. `ollama ps` muestra `qwen-local` y si quedó en GPU. En el editor se elige `qwen-local` o `qwen3.5:9b`. Para una tarea de código con razonamiento, se omite `think` o se pone en `true`, y se usa temperatura 0,6.

## Glosario

| Término | En este documento |
| --- | --- |
| Tag | Nombre descargable. Aquí, `qwen3.5:9b`. |
| Q4_K_M | Cuantización de unos 4 bits del archivo por defecto de 6,6 GB. |
| `num_ctx` | Tokens de contexto que Ollama reserva en esa carga. |
| `think` | Campo de la petición. `false` pide la respuesta sin el rastro de razonamiento. |
| Alias | Nombre local, `qwen-local`, creado con un Modelfile. |
| Proyector | Pieza de visión que acompaña al modelo de texto. En este tag ocupa unos 922 MB. |
| `keep_alive` | Tiempo que el modelo sigue cargado tras la última petición. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-qwen35-9b-pdf.sh
```

Hacen falta Pandoc, Google Chrome y `puppeteer-core`. El PDF queda en `docs/qwen3.5-9b.pdf`.

:::
