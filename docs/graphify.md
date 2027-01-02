---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Herramientas · Graphify</p>
<p class="portada-titulo">Graphify</p>
<p class="portada-caso">Instalación, mantenimiento y uso con Grok Build</p>
<div class="portada-capas">
<p><span>CLI local</span>Grafo en graphify-out</p>
<p><span>Grok Build</span>Skill y consultas</p>
<p><span>Hospedado</span>Plugin y MCP remoto</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Manual para instalar Graphify, construir un grafo de un repositorio y consultarlo desde Grok Build, con el CLI local como camino principal y el plugin hospedado como segundo camino.</p>
<ul class="portada-lista">
<li>Instalación del paquete graphifyy y registro de la skill</li>
<li>Primer grafo, consultas diarias y servidor MCP local</li>
<li>Mantenimiento, plugin hospedado y problemas frecuentes</li>
</ul>
<p class="portada-nota">Documento didáctico. Las órdenes, rutas y el valor de plataforma <code>cursor</code> se dejan como los publica Graphify, porque el instalador todavía usa ese nombre. Grok Build se llamaba antes Cursor.</p>
</div>
</section>

# Graphify

**Graphify** convierte un repositorio —código, documentos, esquemas SQL, configuraciones y PDF— en un **grafo de conocimiento** que se puede consultar. Cada nodo es un concepto, un símbolo o un archivo. Cada arista es una relación, con una etiqueta de procedencia: extraída del fuente, inferida o ambigua.

Este texto cubre dos productos que se llaman Graphify y que no se instalan igual:

| Producto | Dónde vive el grafo | Cómo se usa en Grok Build |
| --- | --- | --- |
| CLI local, paquete `graphifyy` | En la máquina, carpeta `graphify-out/` | Skill `/graphify`, terminal y MCP local |
| Graphify hospedado | En el espacio de trabajo de Graphify | Plugin y MCP `https://api.graphify.com/mcp` |

El CLI es de código abierto, licencia Apache 2.0, repositorio [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify). El sitio oficial es [graphify.com](https://graphify.com). El paquete de PyPI se llama **`graphifyy`**, con dos y griegas. El comando que se ejecuta es `graphify`. **`graphify.net` no es el sitio oficial** y no está afiliado.

Grok Build se llamaba antes Cursor. El instalador del CLI todavía usa `--platform cursor`. Las reglas y el MCP de proyecto siguen en `.cursor/`. Este documento nombra el producto Grok Build y deja esas rutas como las escribe Graphify.

## Cómo usar esta guía

Orden recomendado:

1. Distinguir el CLI local del plugin hospedado.
2. Instalar `graphifyy` y registrar la skill en Grok Build.
3. Construir el primer grafo y leer `graphify-out/`.
4. Consultar con citas de archivo y abrir el fuente.
5. Conectar el MCP local solo si hace falta.
6. Mantener el grafo al día.
7. Conectar el plugin hospedado si el repositorio ya está indexado en Graphify.
8. Resolver los problemas frecuentes, las buenas prácticas y el glosario.

El CLI no necesita cuenta de Graphify. El plugin hospedado sí. No hace falta conectar los dos para el trabajo diario.

## Qué es Graphify

Un agente que solo busca texto ve coincidencias. Un grafo ve relaciones: quién llama a una función, qué módulo usa un almacén de sesión, qué archivo declara un símbolo. Graphify construye ese mapa y lo sirve a la persona y al agente.

Tres hechos conviene no mezclar:

1. **El código se extrae en local.** El análisis del AST no llama a un modelo y no pide clave de API.
2. **Los documentos, PDF e imágenes sí pueden usar un modelo.** En el flujo de la skill, ese modelo es el del asistente. En terminal, hay que elegir un backend o limitar la extracción al código.
3. **La consulta lee el grafo guardado.** Si el grafo es viejo, la respuesta es vieja. Hay que actualizarlo después de cambiar el código.

<figure>
<img src="../diagramas/export/graphify-dos-caminos.svg" alt="Eleccion entre el CLI local y el plugin hospedado">
<figcaption>Figura 1. Hay dos caminos. El CLI construye el grafo en la máquina. El plugin consulta repositorios ya indexados en Graphify. Fuente: <code>diagramas/mermaid/graphify/dos-caminos.mmd</code>.</figcaption>
</figure>

| Pregunta | CLI local | Plugin hospedado |
| --- | --- | --- |
| ¿Lee archivos locales que aún no están indexados? | Sí | No |
| ¿Necesita cuenta de Graphify? | No | Sí |
| ¿Dónde queda `graph.json`? | `graphify-out/` | En el servicio |
| ¿Cómo se consulta desde Grok Build? | Skill `/graphify` o MCP local | Herramientas MCP hospedadas |
| ¿Quién actualiza el grafo? | La persona, un hook o `graphify watch` | Graphify, tras cada push a la rama por defecto |

El CLI sirve el grafo sin cuenta. El hospedado sirve repositorios que ya están en el espacio de trabajo de Graphify, y añade memoria, wiki y revisión de pull requests según el plan. Este documento usa el CLI como eje y el plugin como segundo camino.

## Requisitos

| Requisito | Cómo comprobarlo |
| --- | --- |
| Python 3.11.5 a 3.14 | `uv` descarga una versión compatible si hace falta. Con `pip`, `python3 --version`. |
| `uv` o `pipx` | `uv --version` o `pipx --version` |
| Un asistente, para el flujo de la skill | Grok Build, en esta guía |
| Terminal, para el CLI solo | Nada más. La extracción de código no pide clave de API. |

En macOS, `uv` se instala con Homebrew:

```bash
brew install uv
uv --version
```

En Linux, el instalador de `uv` es:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Después hay que abrir una terminal nueva. En Windows, desde PowerShell:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

El CLI autónomo funciona sin asistente. La skill sirve para que Grok Build construya y consulte el grafo con `/graphify`.

## Instalación del CLI

La instalación recomendada usa `uv`. El paquete se llama `graphifyy`. El comando se llama `graphify`.

```bash
uv tool install graphifyy
graphify --version
```

Si ya se instalan herramientas de línea de órdenes con `pipx`:

```bash
pipx install graphifyy
```

Si se gestiona Python a mano, por ejemplo en un entorno virtual:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install graphifyy
```

En Windows, el ejecutable de un entorno virtual es `.venv\Scripts\python.exe`.

### PATH

Si la terminal no encuentra `graphify` después de `uv tool install graphifyy`:

```bash
uv tool update-shell
```

Luego hay que abrir una terminal nueva. Con `pipx`, el equivalente es `pipx ensurepath`. Una aplicación gráfica puede necesitar la ruta absoluta del ejecutable aunque la terminal sí encuentre el comando.

### Extras

Los extras se instalan solo si el flujo los pide. En zsh hay que entrecomillar los corchetes.

| Capacidad | Instalación con uv |
| --- | --- |
| Servidor MCP | `uv tool install "graphifyy[mcp]"` |
| Vigilancia de archivos | `uv tool install "graphifyy[watch]"` |
| PDF | `uv tool install "graphifyy[pdf]"` |
| SQL | `uv tool install "graphifyy[sql]"` |
| Terraform | `uv tool install "graphifyy[terraform]"` |
| Documentos de oficina | `uv tool install "graphifyy[office]"` |
| Backend local con Ollama | `uv tool install "graphifyy[ollama]"` |
| Clustering Leiden | `uv tool install "graphifyy[leiden]"` |

Se pueden combinar: `uv tool install "graphifyy[mcp,watch]"`. Si `uv` informa que el paquete ya está instalado, `--reinstall` sustituye el entorno de la herramienta por los extras pedidos.

## Registro en Grok Build

La skill se registra con el valor de plataforma `cursor`, porque el instalador todavía usa ese nombre:

```bash
graphify install --platform cursor
```

Sin `--platform`, `graphify install` apunta a Claude Code. Para Grok Build hay que pasar `cursor`.

El instalador escribe la skill y una regla `.cursor/rules/graphify.mdc`. Informa de los archivos que escribe. El destino depende de si el registro es de usuario o de un proyecto.

Registro de usuario, para todos los repositorios de esa cuenta:

```bash
graphify install --platform cursor
```

Registro de proyecto, desde la raíz del repositorio, cuando la skill debe viajar con el código:

```bash
graphify install --project --platform cursor
```

Hay que **revisar la lista de archivos antes de versionarlos**. El registro de usuario y el de proyecto viven en sitios distintos. `graphify install` no lee claves ni tokens y no hace llamadas de red.

Si la skill no aparece, hay que recargar Grok Build y confirmar que el registro quedó en el alcance previsto.

## Primer grafo

<figure>
<img src="../diagramas/export/graphify-instalacion.svg" alt="Instalacion y primer grafo en Grok Build">
<figcaption>Figura 2. Se instala el paquete, se registra la skill, se abre el repositorio y se construye el grafo. Fuente: <code>diagramas/mermaid/graphify/instalacion.mmd</code>.</figcaption>
</figure>

### Desde Grok Build

Abrir el proyecto en Grok Build. Elegir la skill de Graphify y enviar:

```text
/graphify .
```

`/graphify` es una instrucción para el agente, no un comando de la terminal. El asistente detecta, extrae, agrupa y resume el informe. Escribe `graphify-out/` en la máquina. El código se extrae en local. La extracción semántica de documentos y medios puede usar el modelo del asistente.

### Desde la terminal

Para un grafo solo de código, sin llamar a un modelo:

```bash
cd tu-repositorio
graphify extract . --code-only
graphify cluster-only . --no-label
```

`--code-only` omite documentos y medios. `cluster-only . --no-label` escribe el informe y la vista HTML sin nombrar comunidades con un modelo. Si se quita `--no-label`, las comunidades se nombran con un backend de modelo.

Para comprobar que el grafo responde:

```bash
graphify god-nodes --top 5
```

Deben aparecer los cinco símbolos más conectados. Si el comando no encuentra el grafo, hay que ejecutarlo desde la carpeta que contiene `graphify-out/`, o pasar `--graph graphify-out/graph.json`.

### Salida

Tras el primer recorrido aparece:

```text
graphify-out/
├── graph.json
├── graph.html
├── GRAPH_REPORT.md
├── manifest.json
└── cache/
```

| Archivo | Para qué sirve |
| --- | --- |
| `graph.json` | Grafo que leen las consultas del CLI y el MCP local |
| `GRAPH_REPORT.md` | Conceptos, comunidades y preguntas sugeridas |
| `graph.html` | Grafo interactivo, para abrir en el navegador |
| `manifest.json` | Huellas de los archivos ya extraídos |
| `cache/` | Caché de extracción; conviene añadirla a `.gitignore` |

Se pueden versionar `graph.json` y `GRAPH_REPORT.md` si el equipo quiere compartir el mismo grafo. El grafo puede contener texto del fuente, etiquetas, rutas y conceptos de documentos. Hay que guardarlo en un sitio acorde con ese material.

### Coste del primer recorrido

El código se extrae del AST y no usa un modelo. Documentos, PDF e imágenes pasan por el modelo. Vídeo y audio se transcriben en local y luego se tratan como texto. El CLI no pide confirmación ni muestra una estimación previa. Al terminar, imprime el coste y lo guarda en `graphify-out/cost.json`.

Para omitir el modelo:

```bash
graphify extract . --code-only
```

También se puede fijar `GRAPHIFY_BACKEND=none`. `graphify update` es siempre solo AST.

Para incluir documentos con un modelo local:

```bash
uv tool install "graphifyy[ollama]"
graphify extract ./docs --backend ollama
```

Graphify usa por defecto el endpoint local de Ollama. Si se apunta a un host remoto, cambia el destino del contenido.

## Uso diario

<figure>
<img src="../diagramas/export/graphify-consulta.svg" alt="Consulta del grafo desde la skill o la terminal">
<figcaption>Figura 3. La pregunta sale de la skill o de la terminal. La respuesta trae citas. El fuente citado se abre antes de fiarse. Fuente: <code>diagramas/mermaid/graphify/consulta.mmd</code>.</figcaption>
</figure>

Cuando el grafo existe, se pide a Grok Build que responda desde él y cite los archivos:

> Usa Graphify para explicar el flujo de autenticación. Cita los archivos fuente y distingue las relaciones explícitas de las inferidas.

También se consulta desde la terminal:

```bash
graphify query "flujo de autenticacion"
```

`query`, `path` y `explain` leen `graph.json` en local. No llaman a un modelo. `query` acepta una pregunta en lenguaje natural, pero empareja palabras con nombres de nodos, docstrings y rutas. Conviene usar nombres que aparecen en el código.

### Órdenes de consulta

| Orden | Para qué |
| --- | --- |
| `graphify query "..."` | Recorre desde los nodos que coinciden y devuelve un subgrafo recortado a un presupuesto de tokens |
| `graphify path "A" "B"` | Camino más corto entre dos símbolos |
| `graphify explain "Simbolo"` | Un nodo, su fuente y sus conexiones |
| `graphify god-nodes --top 5` | Los símbolos más conectados |

En Grok Build, las mismas órdenes llevan el prefijo `/graphify`:

| Orden de la skill | Qué hace |
| --- | --- |
| `/graphify query "..."` | Consulta el grafo |
| `/graphify path "AuthModule" "Database"` | Camino entre dos conceptos |
| `/graphify explain "SessionStore"` | Explicación de un nodo |
| `/graphify . --update` | Reextrae solo archivos nuevos o cambiados |
| `/graphify . --mode deep` | Extracción más lenta, con aristas `INFERRED` más ricas |
| `/graphify . --wiki` | Wiki legible por el agente, un artículo por comunidad |

### Cómo leer una respuesta

Cada línea `NODE` es un concepto con archivo y línea. Cada línea `EDGE` es una relación y el sitio del código. La confianza de la arista dice de dónde salió:

| Etiqueta | Significado |
| --- | --- |
| `EXTRACTED` | Se leyó del fuente |
| `INFERRED` | La derivó un resolutor, no una coincidencia sintáctica directa |
| `AMBIGUOUS` | Había varios destinos posibles |

Si la salida dice `TRUNCATED`, hay que subir `--budget` o acotar la pregunta. El valor por defecto de `query` es 2000 tokens.

```bash
graphify query "autenticacion y sesion" --budget 1500
graphify query "validacion de peticion" --dfs --budget 1500
graphify path "login" "normalize_email"
graphify explain "normalize_email"
```

`--dfs` sigue una cadena en profundidad. `path` respeta la dirección guardada; `--undirected` ignora la dirección. `path` y `explain` piden nombres, no preguntas. Si un nombre es ambiguo, el código de salida es 3. Si no hay nodo, el código es 4.

Una petición útil al asistente:

> Usa Graphify para trazar cómo una petición llega a la persistencia. Muestra el camino y las referencias al fuente. Marca las aristas inferidas o ambiguas, y dime si el grafo no tiene evidencia.

**La respuesta es contexto del grafo, no un resultado verificado.** Hay que abrir el archivo y la línea citados antes de fiarse. Una arista `INFERRED` se comprueba en el fuente. La ausencia de un camino no prueba que dos sistemas sean independientes.

## MCP local

El servidor `graphify-mcp` lee `graphify-out/graph.json` y lo expone como herramientas MCP. Sirve cuando el cliente habla MCP y no usa skills, o cuando varias personas o agentes deben leer el mismo grafo.

Primero hay que construir el grafo. Luego se instala el extra:

```bash
uv tool install "graphifyy[mcp]"
```

En Grok Build, la entrada va en `mcp.json`. Hay que usar una **ruta absoluta**: las aplicaciones gráficas suelen arrancar en otra carpeta.

```json
{
  "mcpServers": {
    "graphify": {
      "command": "graphify-mcp",
      "args": ["/ruta/absoluta/al/repo/graphify-out/graph.json"]
    }
  }
}
```

Para todos los proyectos, el archivo es `~/.cursor/mcp.json`. Para un solo repositorio, `.cursor/mcp.json` en la raíz. Hay que conservar los demás servidores que ya estén en el archivo.

Si el cliente no encuentra `graphify-mcp`, hay que reinstalar el extra o usar la ruta absoluta del ejecutable:

```bash
uv tool install --reinstall "graphifyy[mcp]"
```

Tras recargar los servidores MCP, se pide `graph_stats`. El servidor recarga `graph.json` cuando el archivo cambia, así que `graphify update .` o un hook mantienen las respuestas al día.

| Herramienta | Para qué |
| --- | --- |
| `query_graph` | Subgrafo acotado a una pregunta |
| `get_node` | Un nodo por etiqueta o identificador |
| `get_neighbors` | Conexiones de un nodo |
| `shortest_path` | Camino entre dos nodos |
| `graph_stats` | Recuento de nodos, aristas y comunidades |
| `god_nodes` | Nodos más conectados |

**No mezclar este servidor con el hospedado bajo el mismo nombre.** Si el plugin y una entrada de `mcp.json` conviven, cada herramienta de Graphify aparece dos veces. Tampoco conviene tener la misma entrada en `~/.cursor/mcp.json` y en `.cursor/mcp.json`.

<figure>
<img src="../diagramas/export/graphify-mcp.svg" alt="Eleccion entre MCP local y MCP hospedado">
<figcaption>Figura 4. El MCP local sirve <code>graph.json</code> de la máquina. El MCP hospedado lee repositorios indexados. En <code>mcp.json</code> queda una sola entrada <code>graphify</code>. Fuente: <code>diagramas/mermaid/graphify/mcp.mmd</code>.</figcaption>
</figure>

Para un equipo, `graphify-mcp` también puede servir HTTP en `127.0.0.1`, con clave de API. Ese modo queda fuera del uso diario de esta guía.

## Mantenimiento

<figure>
<img src="../diagramas/export/graphify-mantener.svg" alt="Actualizar el grafo tras un cambio de codigo, documentos o git">
<figcaption>Figura 5. El código se actualiza con <code>graphify update</code> o con un hook. Los documentos piden <code>/graphify . --update</code>. Fuente: <code>diagramas/mermaid/graphify/mantener.mmd</code>.</figcaption>
</figure>

### Actualizar el paquete y la skill

```bash
uv tool upgrade graphifyy
graphify install --platform cursor
```

Hay que volver a registrar la skill para que los archivos coincidan con el paquete. Si se instalaron hooks de git, `graphify hook install` se ejecuta otra vez después de mover o reinstalar el entorno de Python: los hooks guardan la ruta del intérprete que los instaló.

### Actualizar el grafo

Las consultas leen el grafo guardado. Tras cambiar el código:

```bash
graphify update .
```

`update` reextrae código sin modelo. Si cambiaron documentos, papeles o imágenes:

```text
/graphify . --update
```

Un refresco solo de código no sustituye un refresco semántico de documentos. `graphify check-update .` indica si hay un refresco de documentos pendiente.

Tras un refactor grande, Graphify puede negarse a escribir un grafo más pequeño. Hay que leer el aviso. Si la reducción es intencionada:

```bash
graphify update . --force
```

Si hace falta regenerar la vista HTML:

```bash
graphify export html
```

### Hooks de git

Una vez por repositorio, después de construir el grafo:

```bash
graphify hook install
graphify hook status
```

El estado esperado es:

```text
post-commit: installed
post-checkout: installed
post-merge: installed
post-rewrite: installed
merge driver: registered
```

| Hook | Se dispara tras | Qué reconstruye |
| --- | --- | --- |
| `post-commit` | `git commit` | Solo los archivos de ese commit |
| `post-checkout` | Cambio de rama | El grafo de código entero |
| `post-merge` | `git merge` y `git pull` que fusiona | El grafo de código entero |
| `post-rewrite` | Un rebase, incluido `git pull --rebase` | El grafo de código entero |

Con los hooks instalados no hace falta `graphify update .` después de `git pull`. El trabajo corre en segundo plano: una consulta justo después del commit o del pull puede ver todavía el grafo viejo. El registro queda en `~/.cache/graphify-rebuild.log`.

Los hooks no llaman a un modelo. Los documentos, PDF e imágenes siguen pidiendo `/graphify . --update`. Para un solo comando de git se puede saltar el hook:

```bash
GRAPHIFY_SKIP_HOOK=1 git pull
```

`graphify hook uninstall` quita solo los bloques de Graphify. `graphify uninstall` sin `--project` también quita los hooks y el merge driver.

Hay un límite conocido: si el grafo se construyó con `--code-only`, el siguiente cambio de rama, merge o rebase puede reconstruirlo incluyendo documentos. Hasta que eso se corrija, los documentos que deban quedar fuera se añaden a `.graphifyignore`.

### Vigilancia

El extra `watch` reconstruye el grafo unos segundos después de guardar un archivo de código:

```bash
uv tool install "graphifyy[watch]"
graphify watch .
```

Se detiene con Ctrl+C. El vigilante solo corre mientras esa terminal está abierta, así que los hooks son el hábito por defecto. Si cambia un documento, el vigilante escribe `graphify-out/needs_update` y pide `/graphify --update`. No llama a un modelo por su cuenta.

### Archivos que no deben entrar

Graphify respeta los archivos de ignore. En la raíz del repositorio se puede añadir `.graphifyignore`:

```text
node_modules/
dist/
coverage/
*.generated.py
```

`graphify extract --no-gitignore` deja de aplicar las reglas de Git y conserva `.graphifyignore`. Solo tiene sentido cuando un fuente ignorado debe entrar al grafo.

Graphify no recorre directorios que son enlaces simbólicos. Hay que extraer desde la carpeta que contiene los archivos reales.

### Desinstalación

Quitar la skill de todos los agentes registrados, y también los hooks si estaban instalados:

```bash
graphify uninstall
```

Si la skill se instaló en un repositorio con `--project`, desde ese repositorio:

```bash
graphify uninstall --project
```

`--purge` borra también `graphify-out/` de la carpeta actual. Sin `--purge`, el grafo se conserva.

Para quitar el paquete:

```bash
uv tool uninstall graphifyy
```

Con `pipx`, `pipx uninstall graphifyy`. Con `pip`, `pip uninstall graphifyy`.

## Plugin hospedado

El plugin de Grok Build conecta el asistente a los repositorios indexados en el espacio de trabajo de Graphify. El servidor MCP hospedado es `https://api.graphify.com/mcp`. El inicio de sesión es OAuth, en el navegador. **No hay clave de API.**

El hospedado **no lee archivos locales que no estén indexados**. Para construir un grafo desde los archivos de la máquina se usa el CLI.

### Antes de conectar

- Una cuenta de Graphify. Se puede crear al conectar. El plan Free no pide tarjeta.
- Al menos un repositorio con estado Indexed.

### Instalar y entrar

1. En Grok Build, abrir Customize, buscar Graphify, instalar y elegir alcance de usuario o de proyecto. O escribir `/add-plugin graphify` en el chat del agente.
2. Grok Build muestra `Needs login` junto a `graphify` hasta terminar el inicio de sesión. Abrir los ajustes MCP, elegir `graphify` y completar el acceso en el navegador. Elegir el espacio de trabajo que guarda los repositorios.
3. Comprobar la conexión:

```text
Usa la herramienta list_repositories de Graphify y muestra los repositorios a los que tengo acceso. Si la herramienta falla, informa el error en lugar de adivinar.
```

La lista debe coincidir con el espacio de trabajo elegido.

El plugin añade `https://api.graphify.com/mcp` y una regla sobre cuándo usar Graphify. El código del plugin está en Graphify-Labs/graphify-cursor-plugin.

### Añadir el servidor a mano

Si el equipo bloquea plugins del marketplace, se puede registrar solo el MCP. Hay que elegir **un** camino: el plugin y la entrada manual juntos muestran cada herramienta dos veces.

En `~/.cursor/mcp.json`, para todos los proyectos:

```json
{
  "mcpServers": {
    "graphify": {
      "url": "https://api.graphify.com/mcp"
    }
  }
}
```

Para un solo repositorio, la misma entrada va en `.cursor/mcp.json`. Si el servidor se añadió a mano, se puede fijar un repositorio por defecto con `?repo=owner/name`, por ejemplo `https://api.graphify.com/mcp?repo=Graphify-Labs/graphify`. Un repositorio nombrado en la llamada sigue ganando.

### Preguntar

Elegir un repositorio de la lista y nombrar el símbolo, el archivo o la zona:

- Quién llama a la función que valida un token de sesión.
- Qué se rompería si cambia la interfaz pública de este módulo.
- Cómo llegan las peticiones al servicio de facturación.

Las respuestas son evidencia del grafo de los archivos indexados. Hay que abrir las líneas que cita la respuesta antes de fiarse. Algunas herramientas escriben memoria del espacio de trabajo: conviene leer cada petición antes de aprobarla.

### Desconectar

Borrar la entrada `graphify` de `~/.cursor/mcp.json`, o de `.cursor/mcp.json` si el alcance era un repositorio, y recargar Grok Build. Si el plugin sigue instalado, también hay que quitarlo desde Customize para que no vuelva a registrar el servidor.

## Problemas frecuentes

| Qué se ve | Qué hacer |
| --- | --- |
| `uv tool install graphify` no encuentra el paquete | El nombre tiene dos y griegas. Instalar `graphifyy`. |
| `graphify: command not found` | `uv tool update-shell` o `pipx ensurepath`, y abrir una terminal nueva. Confirmar que se instaló `graphifyy`. |
| Grok Build no reconoce `/graphify` | Registrar con `graphify install --platform cursor` y recargar Grok Build. Confirmar el alcance de usuario o de proyecto. |
| No aparece `graphify-out/` tras `/graphify .` | Enviar la orden en el chat del agente, en la raíz del repositorio, no en una terminal. |
| `graph.json` no existe | Construir el grafo antes de consultar. Prueba local: `graphify extract . --code-only`. |
| La respuesta refleja código viejo | `graphify update .` y volver a consultar. Tras un hook, esperar un momento: el rebuild corre en segundo plano. |
| Cada herramienta de Graphify aparece dos veces | Graphify está conectado dos veces: plugin más `mcp.json`, o las dos copias de `mcp.json`. Dejar una. |
| `Needs login` junto a `graphify` | Abrir los ajustes MCP de Grok Build, elegir `graphify` y terminar el inicio de sesión en el navegador. |
| Las herramientas hospedadas no listan repositorios | El repositorio no está indexado, o está en otro espacio de trabajo. |
| `graphify-mcp: command not found` | El extra `mcp` no está en el entorno del `PATH`. `uv tool install --reinstall "graphifyy[mcp]"`. |
| `No matching nodes found` | `query` empareja palabras con etiquetas. Usar nombres de símbolo o de archivo, no una frase larga. |
| `No directed path` | Añadir `--undirected` si se busca conectividad y no un camino dirigido. |

Si un cliente MCP no encuentra Graphify, conviene la ruta absoluta del ejecutable. Si el MCP local se desconecta o no muestra herramientas, hay que ejecutar a mano el comando configurado y leer stderr: extra, ruta del ejecutable y ruta del grafo.

## Buenas prácticas

**Instalar el paquete correcto.** `graphifyy` en PyPI y Graphify-Labs/graphify en GitHub. Desconfiar de nombres parecidos y de `graphify.net`.

**Registrar la plataforma explícita.** `graphify install --platform cursor` para Grok Build. Revisar los archivos antes de versionar un registro de proyecto.

**Empezar por el código.** `graphify extract . --code-only` construye el mapa sin modelo. Los documentos se añaden cuando hacen falta.

**Pedir citas.** Toda respuesta útil nombra archivo y línea, y distingue `EXTRACTED` de `INFERRED`. El fuente se abre antes de cambiar código.

**Mantener el grafo.** Hooks para el día a día. `graphify update .` si no hay hooks. `/graphify . --update` cuando cambian documentos.

**Una sola entrada MCP.** El servidor local y el hospedado no comparten el nombre `graphify` a la vez. El plugin y `mcp.json` tampoco.

**Excluir ruido.** `node_modules/`, `dist/` y el código generado van a `.graphifyignore` si ensucian el grafo.

**Tratar el grafo como el fuente.** `graph.json` puede llevar texto del repositorio. No se publica en un sitio más abierto que el código.

## Glosario

| Término | En este documento |
| --- | --- |
| Graphify | Producto que construye y sirve un grafo de conocimiento de un repositorio. |
| `graphifyy` | Nombre del paquete oficial en PyPI. Lleva dos y griegas. |
| `graphify` | Comando del CLI. |
| Grok Build | Asistente de código. Antes se llamaba Cursor. |
| `--platform cursor` | Valor que el instalador del CLI usa todavía para Grok Build. |
| Skill | Procedimiento que Grok Build carga para construir y consultar el grafo. |
| `graphify-out/` | Carpeta local con el grafo, el informe, la vista HTML y la caché. |
| `graph.json` | Grafo que leen las consultas y el MCP local. |
| AST | Árbol de sintaxis del código. La extracción local lo recorre sin modelo. |
| Comunidad | Grupo de nodos relacionados que el clustering reúne. |
| `EXTRACTED` | Arista leída del fuente. |
| `INFERRED` | Arista derivada por un resolutor. Hay que comprobarla. |
| `AMBIGUOUS` | Arista con varios destinos posibles. |
| MCP | Protocolo con el que Grok Build llama herramientas de un servidor. |
| MCP local | `graphify-mcp` sobre el `graph.json` de la máquina. |
| MCP hospedado | `https://api.graphify.com/mcp`, con OAuth y repositorios indexados. |
| Hook | Script de git que reconstruye el grafo de código tras un evento. |
| `.graphifyignore` | Lista de rutas que no deben entrar al grafo. |
| `--purge` | Opción de `uninstall` que borra también `graphify-out/`. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. Los diagramas salen de `diagramas/mermaid/graphify`. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-graphify-pdf.sh
```

Hacen falta Pandoc, Google Chrome, Node, `puppeteer-core` y `@mermaid-js/mermaid-cli`. El PDF queda en `docs/graphify.pdf`.

:::
