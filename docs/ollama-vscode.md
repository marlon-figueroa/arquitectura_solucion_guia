---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Ollama · VS Code</p>
<p class="portada-titulo">Ollama para<br>VS Code</p>
<p class="portada-caso">Modelos locales en el editor</p>
<div class="portada-capas">
<p><span>Disco</span>Modelos descargados</p>
<p><span>Memoria</span>Modelos cargados</p>
<p><span>Editor</span>Chat en localhost</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo dejar el daemon de Ollama en marcha y los modelos disponibles para que Visual Studio Code los consuma en la misma máquina, por el puerto 11434.</p>
<ul class="portada-lista">
<li>Linux, macOS y Windows 11</li>
<li>Alias, precarga y contexto</li>
<li>Extensión de VS Code y la API</li>
</ul>
<p class="portada-nota">Documento didáctico. Los nombres de modelo son de ejemplo; el tag tiene que existir en la biblioteca en el momento del pull.</p>
</div>
</section>

# Ollama para VS Code

**Ollama** descarga un modelo, lo guarda en disco y lo sirve por HTTP en la propia máquina. Visual Studio Code habla con ese proceso. El editor carga el modelo cuando el daemon ya lo tiene.

Este texto cubre el daemon local, el ciclo del modelo en disco y en memoria, y el consumo desde VS Code en la misma máquina. El servicio se explica en Linux con systemd y en Windows 11 con la aplicación de bandeja. macOS queda en un apartado más corto. La API y el editor son los mismos en los tres. Quedan fuera el catálogo de modelos, el entrenamiento, un clúster y las pantallas concretas de cada extensión, que siguen su propia documentación. Los ejemplos usan el tag `qwen3.6` y el alias `codigo`. Sustituye el tag por el que vayas a descargar.

## Qué es Ollama

Hay tres piezas, y conviene no mezclarlas:

| Pieza | Qué es |
| --- | --- |
| CLI `ollama` | El comando con el que descargas, listas y paras modelos. Habla con el daemon por HTTP. |
| Daemon | El proceso de larga duración. Escucha en `127.0.0.1:11434` y es quien carga el modelo en memoria. |
| Modelo | Archivos en disco (el peso) y, cuando alguien lo pide, una copia cargada en RAM o en la GPU. |

Un modelo **disponible** para el editor cumple las dos primeras condiciones. La tercera acelera la primera respuesta:

1. El daemon está en marcha y acepta conexiones en el puerto 11434.
2. El modelo está en disco y aparece en `ollama list` (la API lo publica en `/api/tags`).
3. Opcional: el modelo ya está cargado en memoria, así la primera petición del editor no espera la carga.

`ollama pull` deja el modelo en disco. `ollama run` abre un chat en la terminal. Para VS Code bastan el pull y el daemon: el chat del editor habla con ese proceso por HTTP.

## Instalación y servicio en Linux

El camino habitual es el [instalador publicado por el proyecto](https://ollama.com/install.sh). Crea el usuario de sistema `ollama`, instala el binario y registra la unidad `ollama.service`. Conviene leer el script antes de ejecutarlo. La [instalación manual](https://docs.ollama.com/linux) está documentada aparte, por si prefieres bajar el paquete y escribir la unidad a mano.

```bash
curl -fsSL https://ollama.com/install.sh | sh
systemctl status ollama.service
ollama --version
```

La unidad que deja el instalador arranca `ollama serve` con el usuario `ollama`, reinicia el proceso si muere y queda habilitada en el arranque. El día a día es `systemctl`:

| Comando | Efecto |
| --- | --- |
| `systemctl status ollama` | Muestra si el daemon está activo y las últimas líneas de log. |
| `sudo systemctl start ollama` | Arranca el daemon si estaba parado. |
| `sudo systemctl stop ollama` | Para el daemon. Los modelos cargados salen de la memoria. |
| `sudo systemctl restart ollama` | Para y vuelve a arrancar. Hace falta tras cambiar variables de entorno. |
| `sudo systemctl enable ollama` | Deja la unidad en el arranque del sistema. El instalador ya lo hace. |
| `journalctl -u ollama -e` | Sigue el log del servicio. Ahí aparecen fallos de memoria, de GPU y de descarga. |

Comprueba que escucha solo en localhost:

```bash
ss -tln | grep 11434
curl -sf http://127.0.0.1:11434/api/tags
```

La primera línea debe mostrar `127.0.0.1:11434`. La segunda responde JSON. Una lista vacía es normal hasta el primer `ollama pull`: el daemon está bien; todavía no hay modelos.

Para actualizar en Linux se vuelve a ejecutar el mismo instalador. Los archivos de modelos no se borran con esa actualización.

Las variables del daemon no van en el perfil del usuario que abre la terminal. El proceso es de systemd y corre como `ollama`, así que se declaran en un drop-in:

```bash
sudo systemctl edit ollama.service
```

```ini
[Service]
Environment="OLLAMA_KEEP_ALIVE=24h"
Environment="OLLAMA_MAX_LOADED_MODELS=1"
Environment="OLLAMA_CONTEXT_LENGTH=8192"
```

Guarda, recarga y reinicia:

```bash
sudo systemctl daemon-reload
sudo systemctl restart ollama
systemctl show ollama -p Environment
```

`systemctl show` confirma que el proceso recibió las variables. Un `export` en la shell solo llega a un `ollama serve` lanzado a mano en esa terminal. El servicio sigue con el entorno del drop-in.

El ejemplo anterior deja un solo modelo cargado, lo retiene 24 horas tras la última petición y fija la ventana de contexto por defecto en 8192 tokens. Más abajo se explica cada variable. En una máquina con margen de memoria se puede subir el número de modelos o la ventana. En una máquina justa, `1` y una ventana corta evitan que el daemon descargue un modelo para hacer sitio a otro a mitad de una respuesta.

## macOS

En macOS el ciclo de vida es el de la aplicación de menú, que es la que describe la documentación del proyecto. La app escucha en el mismo `127.0.0.1:11434` y puede arrancar al iniciar sesión. Se desactiva en Ajustes del sistema, en los ítems de inicio, entrada de Ollama bajo ejecución en segundo plano.

Las variables, con la app, se publican en la sesión gráfica y luego se reinicia Ollama desde el menú:

```bash
launchctl setenv OLLAMA_KEEP_ALIVE "24h"
launchctl setenv OLLAMA_MAX_LOADED_MODELS "1"
launchctl setenv OLLAMA_CONTEXT_LENGTH "8192"
```

`launchctl setenv` vale para la sesión actual. Tras un reinicio del equipo hay que volver a fijarlas, o dejarlas en un agente de launchd propio. Los modelos de la app viven en `~/.ollama/models`.

Homebrew es el otro camino en la misma máquina:

```bash
brew install ollama
brew services start ollama
brew services info ollama
```

`brew services` supervisa `ollama serve` con launchd, en la cuenta del usuario. La API, el puerto y la configuración de VS Code son los mismos que en Linux. Las variables del apartado anterior valen para la app de menú. El servicio de Homebrew lleva las suyas en el agente de launchd con el que arranca: un `launchctl setenv` de la sesión gráfica no le llega.

## Windows 11

En Windows 11 Ollama es una aplicación nativa de la cuenta, con icono en la bandeja. Escucha en el mismo `http://127.0.0.1:11434`. El comando `ollama` queda en `cmd`, PowerShell y la terminal de VS Code. Aquí el proceso lo arranca la app, y las variables viven en el entorno del usuario. WSL es un Linux aparte: si el daemon corre dentro de una distro, el ciclo de vida es el de systemd del apartado anterior, y VS Code en Windows solo lo ve si ese daemon publica el puerto hacia el host.

La [documentación de Windows](https://docs.ollama.com/windows) pide Windows 10 22H2 o posterior, así que Windows 11 entra de lleno. La instalación cabe en el perfil y pide unos 4 GB para el programa; los modelos van aparte y ocupan mucho más. Con NVIDIA hace falta un controlador 551.61 o más reciente. Con AMD, aceleración ROCm v7 o el controlador Vulkan de la Radeon. Vulkan es el camino cuando la tarjeta no expone ROCm.

### Instalación y bandeja

El instalador es `OllamaSetup.exe`, publicado en [ollama.com](https://ollama.com/download). Se instala en la cuenta, sin administrador. El binario queda en `%LOCALAPPDATA%\Programs\Ollama` y el instalador añade esa carpeta al `PATH` del usuario. Para otro directorio del programa:

```text
OllamaSetup.exe /DIR="D:\apps\Ollama"
```

Al terminar, la app queda en la bandeja y arranca con la sesión. Abre una terminal nueva (la que ya estaba abierta puede seguir sin el `PATH` nuevo) y comprueba:

```powershell
ollama --version
netstat -ano | findstr 11434
curl.exe -sf http://127.0.0.1:11434/api/tags
```

`netstat` debe mostrar `127.0.0.1:11434` en `LISTENING`. `curl.exe` responde JSON. Una lista vacía es normal hasta el primer `ollama pull`: la app está bien y todavía no hay modelos.

En PowerShell, `curl` es un alias de `Invoke-WebRequest`. Los ejemplos de esta guía que usan `curl` en Windows van con `curl.exe`, que es el curl de verdad. `Invoke-RestMethod` también vale y aparece más abajo, en la precarga.

| Acción | Dónde |
| --- | --- |
| Ver si sigue en marcha | Icono de Ollama en la bandeja (el área de iconos ocultos del reloj). |
| Cerrar el daemon | Clic en el icono y **Quit**. Cerrar la ventana no basta: el proceso sigue. |
| Volver a abrirlo | Menú Inicio, aplicación Ollama. Hace falta tras cambiar variables. |
| Actualizar | La app baja la versión sola. En el icono, **Restart to update** aplica el paquete. Los modelos se quedan. |
| Quitar el arranque con la sesión | Administrador de tareas, pestaña **Aplicaciones de inicio**, entrada `ollama`, **Deshabilitar**. El ajuste se conserva al actualizar. |
| Desinstalar | Configuración, **Aplicaciones instaladas**. Si moviste los modelos con `OLLAMA_MODELS`, el desinstalador deja esa carpeta. |

El log del daemon está en `%LOCALAPPDATA%\Ollama\server.log`. `app.log` es la interfaz y `upgrade.log` las actualizaciones. Ahí aparecen el fallo de memoria, la GPU elegida y el error de descarga. En el Explorador: `Win+R` y `%LOCALAPPDATA%\Ollama`.

### Variables de la cuenta

La app hereda las variables del usuario y las del sistema. Un `$env:OLLAMA_KEEP_ALIVE = "24h"` en una ventana de PowerShell solo existe en esa ventana, y la bandeja no lo ve. La vía durable es la variable de la cuenta.

En Windows 11: Configuración, buscar «variables de entorno», **Editar las variables de entorno de esta cuenta**. Crea o edita:

| Variable | Valor de ejemplo |
| --- | --- |
| `OLLAMA_KEEP_ALIVE` | `24h` |
| `OLLAMA_MAX_LOADED_MODELS` | `1` |
| `OLLAMA_CONTEXT_LENGTH` | `8192` |
| `OLLAMA_MODELS` | `D:\ollama\models` |

Las tres primeras, escritas en el registro del usuario desde PowerShell:

```powershell
[Environment]::SetEnvironmentVariable('OLLAMA_KEEP_ALIVE', '24h', 'User')
[Environment]::SetEnvironmentVariable('OLLAMA_MAX_LOADED_MODELS', '1', 'User')
[Environment]::SetEnvironmentVariable('OLLAMA_CONTEXT_LENGTH', '8192', 'User')
```

Orden que sí aplica el cambio:

1. Clic en el icono de la bandeja y **Quit**.
2. Guarda las variables.
3. Abre Ollama desde el menú Inicio.
4. Abre una terminal nueva y prueba `ollama ps` después de un `pull` o de la precarga.

La terminal que ya estaba abierta conserva el entorno viejo. `setx` también escribe la variable de usuario y, además, recorta el valor cerca de 1024 caracteres; para estas claves cortas el panel de Configuración o `SetEnvironmentVariable` bastan.

El ejemplo deja un solo modelo cargado, lo retiene 24 horas tras la última petición y fija la ventana en 8192 tokens. El significado de cada variable está en el apartado del ciclo de vida. En un equipo con poca RAM o VRAM, `1` y una ventana corta evitan que la app descargue un modelo para hacer sitio a otro a mitad de una respuesta.

## Dónde viven los modelos

La ruta depende de quién ejecuta el daemon:

| Sistema | Ruta por defecto |
| --- | --- |
| Linux, servicio del instalador | `/usr/share/ollama/.ollama/models` |
| macOS, app o Homebrew en tu usuario | `~/.ollama/models` |
| Windows, app de escritorio | `%USERPROFILE%\.ollama\models` |

Dentro hay dos árboles. `blobs` guarda las capas, identificadas por su digest. `manifests` guarda el nombre que tú usas: organización, modelo y tag. Borrar un tag quita su manifiesto. El espacio de las capas vuelve cuando ningún otro tag las usa.

`OLLAMA_MODELS` cambia el directorio. En Linux el usuario `ollama` necesita lectura y escritura en la ruta nueva. La variable solo apunta al sitio nuevo; lo ya descargado sigue en el anterior. Copia ese árbol o vuelve a hacer `pull`.

```bash
sudo mkdir -p /var/lib/ollama/models
sudo chown -R ollama:ollama /var/lib/ollama
```

```ini
[Service]
Environment="OLLAMA_MODELS=/var/lib/ollama/models"
```

Tras `daemon-reload` y `restart`, `ollama list` debe verse desde la cuenta normal. El CLI llama al daemon por HTTP. Para listar modelos alcanza con que el puerto responda.

En Windows 11 la misma variable es de la cuenta, no de un servicio. Crea la carpeta (por ejemplo `D:\ollama\models`), define `OLLAMA_MODELS` como en el apartado anterior, sal de la bandeja con **Quit** y abre la app desde Inicio. La app corre con tu usuario, así que esa carpeta solo necesita permiso de tu cuenta. Los blobs que ya estaban en `%USERPROFILE%\.ollama\models` siguen ahí hasta que los copies o vuelvas a hacer `pull`.

El espacio se mira en el directorio, que es el que crece con cada pull:

```bash
du -sh /usr/share/ollama/.ollama/models
ollama list
```

`ollama list` es la lista que el editor puede llegar a ver. Una carpeta con blobs y un `ollama list` vacío significan que el daemon está mirando otro directorio: casi siempre un `OLLAMA_MODELS` distinto entre el servicio y la terminal.

## Ciclo de vida del modelo

El tag es el nombre concreto: `qwen3.6` es `qwen3.6:latest` si no escribes otro sufijo. Dos tags pueden compartir capas y ocupar menos de la suma de sus tamaños. El editor pide un nombre. Ese nombre tiene que coincidir con la columna `NAME` de `ollama list`.

```bash
ollama pull qwen3.6
ollama list
ollama show qwen3.6
ollama ps
```

| Comando | Para qué |
| --- | --- |
| `ollama pull qwen3.6` | Descarga el tag y lo deja disponible para la API. |
| `ollama list` | Modelos en disco: nombre, identificador, tamaño y fecha. |
| `ollama show qwen3.6` | Parámetros, plantilla, licencia y detalles del tag. |
| `ollama ps` | Modelos cargados ahora: tamaño, procesador (GPU, CPU o ambos) y hasta cuándo siguen en memoria. |
| `ollama stop qwen3.6` | Descarga ese modelo de la memoria. El archivo en disco sigue. |
| `ollama rm qwen3.6` | Quita el tag del disco. |
| `ollama cp qwen3.6 codigo` | Copia el tag con otro nombre, sin cambiar parámetros. |

`ollama ps` separa disco y memoria. Un modelo puede estar en `ollama list` y ausente de `ollama ps`: está disponible, y la próxima petición pagará la carga. La columna de procesador dice si cupo entero en la GPU (`100% GPU`), si fue a RAM (`100% CPU`) o si quedó repartido. Un modelo partido entre CPU y GPU responde, y responde más lento.

Si no hay memoria para otro modelo, el daemon encola la petición y va soltando modelos inactivos hasta poder cargar el nuevo. En GPU, un modelo adicional solo entra si cabe entero en VRAM. La cola tiene tope (`OLLAMA_MAX_QUEUE`, 512 por defecto). Por encima, la API responde `503`.

Estas variables ajustan ese comportamiento. En Linux van en el drop-in del servicio, en macOS con `launchctl` para la app de menú, y en Windows 11 en las variables de la cuenta. Hacen efecto al reiniciar el daemon:

| Variable | Efecto | Referencia útil |
| --- | --- | --- |
| `OLLAMA_MAX_LOADED_MODELS` | Cuántos modelos pueden estar cargados a la vez, si caben. | Por defecto, 3 por GPU, o 3 si la inferencia es por CPU. En un puesto de una persona, `1` hace el uso de memoria predecible. |
| `OLLAMA_NUM_PARALLEL` | Peticiones simultáneas que atiende cada modelo. | Sin definir o en `0`, Metal elige según la memoria; el resto de backends usa 1. Subirlo reserva más contexto. |
| `OLLAMA_MAX_QUEUE` | Peticiones que esperan antes de rechazar. | 512. El rechazo es un HTTP 503. |
| `OLLAMA_CONTEXT_LENGTH` | Ventana de contexto por defecto, en tokens. | 4096 si no la cambias. Cada petición puede pedir otra con `num_ctx`. |

Cuatro peticiones en paralelo con una ventana de 2048 reservan contexto como una sola ventana de 8192. Por eso subir `OLLAMA_NUM_PARALLEL` y la ventana a la vez es lo que suele dejar el modelo fuera de memoria, aunque `ollama list` lo muestre bien.

## RAM, VRAM y modelos Qwen de ejemplo

El tamaño que importa al elegir modelo son tres cifras distintas:

| Cifra | Qué mide |
| --- | --- |
| Disco | Lo que ocupa el tag al hacer `pull`. Es el número que publica la biblioteca de Ollama. |
| Memoria de pesos | Casi ese mismo tamaño, cargado en VRAM si cabe entero en la GPU, en RAM si va por CPU, o repartido. En un Mac con Apple Silicon la memoria es unificada: VRAM y RAM son el mismo depósito. |
| Ventana reservada | Los tokens que pides con `num_ctx` u `OLLAMA_CONTEXT_LENGTH`. La caché de ese contexto se suma al peso. La ventana que anuncia el modelo es el máximo para el que fue entrenado, y Ollama reserva 4096 tokens si nadie pide más. |

`ollama ps` muestra el tamaño cargado y si fue a GPU, a CPU o a ambos. Esa fila manda sobre la tabla. Los gigabytes de abajo son los que publica la biblioteca de Ollama para el tag por defecto de cada familia. Un tag de más precisión (`q8_0`, `bf16`) pesa más. Tras el `pull`, `ollama show` confirma el archivo que quedó en disco.

La serie de código densa, `qwen2.5-coder`, cabe en puestos pequeños. La ventana que Ollama publica para esos tags es de 32K tokens.

| Tag | Parámetros | Disco | Uso en VS Code |
| --- | --- | --- | --- |
| `qwen2.5-coder:1.5b` | 1,5B, densos | 986 MB | Autocompletado. Cabe junto a otro modelo de chat. |
| `qwen2.5-coder:7b` | 7B, densos | 4,7 GB | Chat de un archivo en un portátil. |
| `qwen2.5-coder:14b` | 14B, densos | 9,0 GB | Chat de un módulo, si la GPU ronda los 12 GB y la ventana sigue corta. |
| `qwen2.5-coder:32b` | 32B, densos | 20 GB | La mayor de esta serie. Pide una GPU de 24 GB para ir entera, con ventana corta. |

Los modelos siguientes son más capaces y anuncian 256K tokens. En un MoE (mezcla de expertos) **todos** los parámetros se cargan en memoria y solo unos se activan en cada token: la velocidad se parece a la de un modelo chico y el sitio en RAM o VRAM es el del total.

| Tag | Parámetros | Disco | Uso en VS Code |
| --- | --- | --- | --- |
| `qwen3-coder:30b` | 30B en total, 3,3B activos | 19 GB | Chat y tareas de agente. Texto. |
| `qwen3.6:27b` | 27B, densos | 18–19 GB | Chat, código e imagen. Cada token usa los 27B, así que calcula más que el MoE de tamaño parecido. |
| `qwen3.6` y `qwen3.6:35b` | 35B en total, unos 3B activos | 23 GB | El tag de los ejemplos de esta guía. Mismo archivo. Texto e imagen. |

`qwen3-coder:480b` publica 290 GB y la propia ficha pide al menos 250 GB de memoria o memoria unificada. Queda fuera de un puesto de escritorio. Existe el tag `:480b-cloud`, que corre fuera de la máquina.

Con una ventana corta (4K–8K, el orden del defecto de Ollama y del alias `codigo` de esta guía) el peso del archivo decide si entra:

| Memoria libre para el modelo | Qué entra entero |
| --- | --- |
| Unos 8 GB de VRAM, o de RAM si va por CPU | `qwen2.5-coder:1.5b` y `:7b`. |
| Unos 12 GB de VRAM | Hasta `qwen2.5-coder:14b`. |
| Unos 16 GB de VRAM | `:14b` con margen. `:27b`, `:30b` y `:35b` se parten o pasan a RAM. |
| Unos 24 GB de VRAM | `:32b`, `qwen3-coder:30b` y `qwen3.6:27b`. `qwen3.6:35b` ocupa 23 GB solo en pesos: la ventana tiene que seguir corta o el modelo se parte. |
| 32 GB unificados | El de 23 GB entra y compite con el sistema y con VS Code. |
| 64 GB de RAM o unificados | El de 23 GB y una ventana más larga. |

Subir la ventana a 64K o a 128K añade la caché encima del peso. La ficha de Qwen3.6 recomienda del orden de 128K para conservar el razonamiento del modelo, y a la vez avisa de que la ventana completa puede quedarse sin memoria. En una GPU de consumo el archivo de 19–23 GB más esa caché no cabe junto: se baja `num_ctx` hasta que `ollama ps` marque `100% GPU`, o se acepta el reparto con la RAM y la respuesta más lenta. Dos modelos a la vez suman sus pesos: un autocompletado de 1 GB y el chat de 23 GB son unos 24 GB, más la caché de cada uno.

## Cuánto tiempo permanece cargado

Tras la última petición, el modelo sigue en memoria **5 minutos** y luego se descarga. La siguiente petición del editor espera otra vez la carga. Ese plazo es `keep_alive`.

Se puede fijar para todo el daemon con `OLLAMA_KEEP_ALIVE`, o en una sola llamada. La llamada gana sobre la variable.

| Valor | Qué hace |
| --- | --- |
| `5m` | El defecto. Minutos, horas (`24h`) o segundos si escribes solo un número. `30` son 30 segundos; media hora es `30m`. |
| `0` | Descarga el modelo al terminar la respuesta. Libera memoria y encarece la siguiente petición. |
| `-1` | Lo deja cargado sin vencimiento, hasta `ollama stop`, un reinicio del daemon o falta de memoria para otro modelo. |

Precargar a mano, y dejarlo residente:

```bash
curl -sf http://127.0.0.1:11434/api/generate \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3.6","keep_alive":-1,"stream":false}'
ollama ps
```

La petición vacía carga el modelo. Puede producir una respuesta corta: es el coste de la precarga. `ollama ps` debe listarlo, y la columna de vencimiento deja de ser unos minutos. El equivalente en el CLI es `ollama run qwen3.6 ""`. Para soltarlo: `ollama stop qwen3.6`, o la misma llamada con `"keep_alive": 0`.

Para un editor que usas todo el día, `OLLAMA_KEEP_ALIVE=24h` o `-1` evita la carga en frío cada vez que vuelves de una pausa. El modelo ocupa RAM o VRAM durante ese tiempo. En un portátil con poca memoria, `30m` o el defecto de `5m` dejan sitio al resto del sistema cuando dejas de preguntar.

## Alias estable y contexto

VS Code guarda el nombre del modelo en su configuración o en el selector. Si mañana cambias el tag descargado, ese nombre se rompe. Un alias local aísla al editor del tag de origen.

`ollama cp qwen3.6 codigo` crea el alias sin tocar parámetros. Un `Modelfile` hace lo mismo y además fija la ventana y la temperatura con las que quieres que el editor lo vea:

```text
FROM qwen3.6
PARAMETER num_ctx 8192
PARAMETER temperature 0.2
```

```bash
ollama create codigo -f Modelfile
ollama list
```

A partir de ahí el editor pide `codigo`. Para apuntar el alias a otro tag, editas el `FROM`, vuelves a ejecutar `ollama create codigo -f Modelfile` y reinicias la conversación en el editor. La configuración de VS Code sigue diciendo `codigo`.

`num_ctx` es la ventana de esa petición o de ese alias. El defecto del servidor, si nadie la cambia, es 4096 (`OLLAMA_CONTEXT_LENGTH`). Una ventana más larga cabe menos veces en la misma GPU. La extensión oficial de VS Code, en sus ajustes, pide una ventana amplia porque el chat puede anunciar el máximo del modelo aunque el daemon haya reservado menos. Si la máquina es justa, baja esa ventana en los ajustes de la extensión o en `num_ctx` del alias hasta que la petición entre en memoria. Una ventana que no cabe falla la respuesta, aunque el modelo esté en `ollama list`.

## Dejarlos listos al arranque

`enable` deja el daemon arriba tras un reinicio del equipo. El modelo sigue en disco y se carga con la primera petición, salvo que alguien lo precargue.

En Linux, una unidad de un solo disparo puede hacer esa precarga cuando `ollama.service` ya está activo. Es un archivo tuyo, por ejemplo `/etc/systemd/system/ollama-codigo.service`:

```ini
[Unit]
Description=Precarga el modelo codigo
After=ollama.service
Requires=ollama.service

[Service]
Type=oneshot
TimeoutStartSec=180
ExecStart=/usr/bin/curl --retry 10 --retry-connrefused --retry-delay 2 -sf http://127.0.0.1:11434/api/generate -H Content-Type:application/json -d {"model":"codigo","keep_alive":-1,"stream":false}
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now ollama-codigo.service
ollama ps
```

`--retry-connrefused` cubre la carrera en la que systemd ya marcó el servicio como activo y el puerto todavía no acepta conexiones. `keep_alive` en `-1` deja el alias residente. `"stream": false` hace que `curl` reciba un solo JSON y cierre, que es lo que la unidad necesita para darse por terminada. Si prefieres que el modelo expire solo, usa `24h` en esa llamada o define `OLLAMA_KEEP_ALIVE` en el daemon y quita el campo de la llamada.

El arranque espera esa carga como máximo tres minutos (`TimeoutStartSec`). La unidad corre en cada arranque y también cuando la activas a mano. El `pull` es previo: sin el tag en disco, el `curl` falla, el daemon sigue en marcha y el fallo queda en el log de esta unidad.

En macOS, con la app ya en los ítems de inicio, la precarga equivalente es el mismo `curl` al entrar en la sesión, o un agente de launchd que lo lance cuando el puerto responda. Las variables de retención (`OLLAMA_KEEP_ALIVE`) siguen siendo las que deciden si el modelo aguanta después de esa primera carga.

En Windows 11 la app de bandeja ya arranca con la sesión. La precarga es una tarea del Programador de tareas que espera a que el puerto conteste y entonces pide el alias. Guarda esto como `%USERPROFILE%\.ollama\preload-codigo.ps1`:

```powershell
$cuerpo = '{"model":"codigo","keep_alive":-1,"stream":false}'
for ($i = 0; $i -lt 15; $i++) {
    try {
        Invoke-RestMethod -Uri 'http://127.0.0.1:11434/api/generate' -Method Post -Body $cuerpo -ContentType 'application/json' | Out-Null
        exit 0
    } catch {
        Start-Sleep -Seconds 2
    }
}
exit 1
```

El bucle da unos treinta segundos a la bandeja para abrir el puerto. Registra la tarea en tu usuario, al iniciar sesión, con medio minuto de retraso:

```powershell
$script = Join-Path $env:USERPROFILE '.ollama\preload-codigo.ps1'
$accion = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -File `"$script`""
$disparo = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$disparo.Delay = 'PT30S'
Register-ScheduledTask -TaskName 'Ollama precarga codigo' -Action $accion -Trigger $disparo
```

Prueba el script a mano antes de depender de la tarea: `powershell -NoProfile -File $env:USERPROFILE\.ollama\preload-codigo.ps1` y luego `ollama ps`. El alias `codigo` tiene que existir ya; si falta, el script sale con error y la app sigue en marcha. `OLLAMA_KEEP_ALIVE` en la cuenta decide si el modelo aguanta cuando la llamada no manda `keep_alive`. Aquí la llamada lo fija en `-1`.

## Contrato que ve VS Code

El editor, o su extensión, es un cliente HTTP. Dos bases cubren casi todos los clientes:

| Base | Quién la usa |
| --- | --- |
| `http://127.0.0.1:11434` | API nativa. La extensión oficial, Continue con proveedor `ollama`, y los clientes que dicen «Ollama». |
| `http://127.0.0.1:11434/v1` | API compatible con OpenAI (`/v1/models`, `/v1/chat/completions`). Clientes que piden una base URL de OpenAI. La clave es obligatoria para muchos SDK y Ollama no la comprueba: cualquier valor, por ejemplo `ollama`, cumple el trámite. |

Comprueba las tres vistas antes de abrir el editor. Si aquí fallan, el fallo está en el daemon o en el disco:

```bash
curl -s http://127.0.0.1:11434/api/tags
curl -s http://127.0.0.1:11434/api/ps
curl -s http://127.0.0.1:11434/v1/models
```

`/api/tags` y `/v1/models` listan lo descargado. `/api/ps` lista lo cargado. El selector del editor sale de la primera lista. Un modelo que solo está en disco aparece en el selector y se carga al primer mensaje. En PowerShell el ejecutable es `curl.exe`: el nombre `curl` a secas llama a `Invoke-WebRequest`.

Los modelos con sufijo `:cloud` se ejecutan fuera de la máquina y piden `ollama signin`. Este documento se queda en los modelos locales: aparecen en `ollama list`, no llevan ese sufijo y no piden sesión. Si quieres que el daemon ignore la nube, la variable `OLLAMA_NO_CLOUD=1` (o `disable_ollama_cloud` en la configuración del servidor) lo deja en local. Hay que reiniciar el daemon después.

## Extensión Ollama en el editor

El proyecto documenta la extensión **Ollama** del Marketplace (`Ollama.ollama`) para usar los modelos en el chat de VS Code. Pide Visual Studio Code 1.127 o posterior. Versiones anteriores del editor no cancelan bien las peticiones de un proveedor de modelos.

1. Instala la extensión.
2. Abre el chat de VS Code.
3. Abre el selector de modelo, al pie del cuadro de texto.
4. Elige un modelo de la sección Ollama.

La extensión descubre los modelos en `http://127.0.0.1:11434`. No hace falta pegar el nombre si `ollama list` ya lo muestra. Tras un `pull` o un `ollama create`, el comando **Ollama: Refresh Models** de la paleta actualiza el selector. **Ollama: Diagnose Models** escribe el diagnóstico en el canal de salida Ollama.

La longitud de contexto que muestra el chat puede ser el máximo del modelo, mayor que la ventana que el daemon reservó. En los ajustes de la extensión, para un modelo local, sube la longitud de contexto hasta cubrir lo que de verdad vas a enviar, recarga la ventana y reintenta. Si esa cifra no entra en memoria, bájala. El síntoma es un error de memoria en `journalctl` (Linux), en `%LOCALAPPDATA%\Ollama\server.log` (Windows 11) o en el canal de salida, con el daemon todavía activo.

El CLI también ofrece `ollama launch` para enlazar herramientas, entre ellas VS Code. El enlace sigue siendo el mismo: daemon en marcha, modelo en `ollama list`, extensión apuntando a localhost.

## Continue y otros clientes

**Continue** habla con el mismo daemon y nombra el modelo en un archivo. La configuración de usuario está en `~/.continue/config.yaml`. En Windows 11 esa ruta es `%USERPROFILE%\.continue\config.yaml`. El campo `model` tiene que ser el nombre de `ollama list` o el alias creado con `ollama create`. `apiBase` sin camino `/v1`, porque el proveedor `ollama` usa la API nativa:

```yaml
name: Local
version: 1.0.0
schema: v1
models:
  - name: Codigo local
    provider: ollama
    model: codigo
    apiBase: http://127.0.0.1:11434
    roles:
      - chat
      - edit
      - apply
  - name: Autocompletado local
    provider: ollama
    model: codigo
    apiBase: http://127.0.0.1:11434
    roles:
      - autocomplete
```

Dos entradas pueden apuntar al mismo alias con roles distintos: una para el chat y otra para el autocompletado. Cada rol activo puede disparar una petición. Con `OLLAMA_NUM_PARALLEL` en 1, la segunda espera. Si el autocompletado usa otro tag más pequeño, habrá dos modelos en disco y, si ambos se piden a la vez, dos cargas. `OLLAMA_MAX_LOADED_MODELS` limita cuántas de esas cargas conviven.

Continue también acepta `model: AUTODETECT` en el proveedor `ollama`. En ese modo rellena el selector con lo que encuentre en el daemon. Sigue haciendo falta que el `pull` se haya hecho antes.

Si una petición falla por memoria de contexto, se puede acotar la ventana en la propia entrada:

```yaml
defaultCompletionOptions:
  contextLength: 4096
```

**Cline** y otras extensiones con proveedor Ollama usan el host `http://127.0.0.1:11434` y el mismo nombre de modelo. Las que solo ofrecen una base de OpenAI usan `http://127.0.0.1:11434/v1` y una clave de relleno. En todos los casos el modelo tiene que estar en `ollama list` antes de elegirla. Un 404 del estilo `model not found, try pulling it first` significa que ese nombre todavía no está en el daemon.

## Red y exposición

El daemon escucha en `127.0.0.1`. VS Code en la misma máquina llega sin abrir el puerto al exterior. La API no trae autenticación: quien alcanza el puerto puede listar modelos y enviar prompts.

`OLLAMA_HOST=0.0.0.0:11434` (o `0.0.0.0`) hace que escuche en todas las interfaces. Hace falta para un editor en otra máquina, y publica el servicio en la red. Si el editor está en el mismo equipo, deja el defecto.

Cuando el cliente sí está en otra máquina de una red de confianza:

- Fija `OLLAMA_HOST` a esa interfaz o a `0.0.0.0` en el drop-in de Linux, o en las variables de la cuenta en Windows 11, y reinicia el daemon.
- Abre el puerto 11434 solo hacia esa red. En Linux, en el firewall del host. En Windows 11, una regla de entrada TCP en el Firewall de Windows, perfil de red privada. Para VS Code en el mismo equipo no hace falta regla: el tráfico a `127.0.0.1` no sale.
- En el editor, cambia `127.0.0.1` por la dirección del host. El nombre del modelo no cambia.
- Pon un proxy con control de acceso delante si la red no es de confianza. Ollama admite ir detrás de un proxy inverso; el proxy es quien debe autenticar.

`OLLAMA_ORIGINS` amplía los orígenes CORS admitidos. El defecto cubre `127.0.0.1`. Una extensión que corre como página con otro origen puede necesitar su origen explícito. El chat de VS Code en la misma máquina, con la extensión oficial, usa el defecto.

## Cuando no responde

| Síntoma | Dónde mirar | Qué suele pasar |
| --- | --- | --- |
| `connection refused` en `curl` o en el editor | `systemctl status ollama`, la app de menú o el icono de la bandeja | El daemon está parado. `start` en Linux, abrir la app en macOS, o menú Inicio en Windows 11. |
| El selector de VS Code no lista modelos | `ollama list` y el canal Ollama | No hay tags, la extensión no ha refrescado, o el daemon que responde no es el que tiene los archivos. **Ollama: Refresh Models**. |
| `model not found` o HTTP 404 | Nombre en el editor frente a `ollama list` | El `model` de la config, o el alias, no coincide con un tag en disco. `pull` o `create`, luego refrescar. |
| La primera respuesta tarda mucho y las siguientes van bien | `ollama ps` | El modelo estaba frío. `keep_alive` corto o vencido. Súbelo o precarga. |
| La primera va bien y, minutos después, vuelve a tardar | Columna de vencimiento en `ollama ps` | Cumplió el `keep_alive` de 5 minutos. Sube `OLLAMA_KEEP_ALIVE` si quieres evitarlo. |
| Error de memoria, y el servicio sigue activo | `journalctl -u ollama` en Linux, o `%LOCALAPPDATA%\Ollama\server.log` en Windows 11, y la ventana de contexto | El tag existe y no cabe con esa ventana o con tantos modelos cargados. Baja `num_ctx`, `OLLAMA_MAX_LOADED_MODELS` o `OLLAMA_NUM_PARALLEL`, o para el otro modelo con `ollama stop`. |
| HTTP 503 | Log del daemon | La cola superó `OLLAMA_MAX_QUEUE`, o el daemon está saturado. Menos clientes en paralelo, o más cola si la memoria aguanta. |
| `ollama list` vacío y el disco tiene blobs | `systemctl show ollama -p Environment` en Linux; en Windows 11, la variable de la cuenta y `server.log` | `OLLAMA_MODELS` apunta a otro directorio que el que estás mirando. En Windows, además, la app se abrió antes de guardar la variable o no se cerró con **Quit**. |

Tras cambiar variables, reinicia el daemon. En Linux, `systemctl restart ollama`: el drop-in entra en el proceso nuevo. En Windows 11, **Quit** en la bandeja y otra vez la app desde Inicio. Tras cambiar el alias o hacer un `pull`, refresca los modelos en el editor. El daemon ya los ve; el selector puede seguir mostrando la lista que tenía en memoria.

## Ejemplo reunido

El mismo alias `codigo`, retenido todo el día y descubierto por la extensión de VS Code. En Linux las variables van al servicio. En Windows 11 van a la cuenta y la app de bandeja.

### Puesto Linux

1. Servicio activo y solo en localhost.
2. Tag en disco y alias `codigo` con una ventana explícita.
3. Retención de 24 horas y un solo modelo cargado.
4. Precarga al arranque.
5. Comprobación HTTP y selector en el chat.

```bash
systemctl status ollama.service
ss -tln | grep 11434
ollama pull qwen3.6
```

`Modelfile`:

```text
FROM qwen3.6
PARAMETER num_ctx 8192
PARAMETER temperature 0.2
```

```bash
ollama create codigo -f Modelfile
```

Drop-in de `systemctl edit ollama.service`:

```ini
[Service]
Environment="OLLAMA_KEEP_ALIVE=24h"
Environment="OLLAMA_MAX_LOADED_MODELS=1"
Environment="OLLAMA_CONTEXT_LENGTH=8192"
```

La unidad `ollama-codigo.service` es el archivo del apartado anterior. Con el alias ya creado:

```bash
sudo systemctl daemon-reload
sudo systemctl restart ollama
sudo systemctl enable --now ollama-codigo.service
ollama ps
curl -s http://127.0.0.1:11434/api/tags
curl -s http://127.0.0.1:11434/v1/models
```

`ollama ps` debe mostrar `codigo` cargado. `/api/tags` y `/v1/models` deben nombrarlo. En VS Code, con la extensión Ollama, el selector del chat ofrece ese nombre tras refrescar los modelos. Un cliente que exija la base de OpenAI apunta a `http://127.0.0.1:11434/v1` y usa el mismo nombre.

Para Continue, la entrada del chat queda así:

```yaml
name: Local
version: 1.0.0
schema: v1
models:
  - name: Codigo local
    provider: ollama
    model: codigo
    apiBase: http://127.0.0.1:11434
    roles:
      - chat
      - edit
      - apply
```

### Puesto Windows 11

1. App en la bandeja, escuchando solo en `127.0.0.1:11434`.
2. Variables de la cuenta: retención de 24 horas, un modelo cargado y ventana de 8192.
3. El mismo `Modelfile` y el alias `codigo`.
4. Precarga al iniciar sesión, con la tarea del apartado anterior.
5. Comprobación HTTP y selector en el chat.

```powershell
ollama --version
netstat -ano | findstr 11434
ollama pull qwen3.6
ollama create codigo -f .\Modelfile
```

Variables de la cuenta y reinicio de la bandeja:

```powershell
[Environment]::SetEnvironmentVariable('OLLAMA_KEEP_ALIVE', '24h', 'User')
[Environment]::SetEnvironmentVariable('OLLAMA_MAX_LOADED_MODELS', '1', 'User')
[Environment]::SetEnvironmentVariable('OLLAMA_CONTEXT_LENGTH', '8192', 'User')
```

**Quit** en el icono y abre Ollama desde el menú Inicio. La tarea `Ollama precarga codigo` es el script del apartado de arranque. Con el alias ya creado:

```powershell
powershell -NoProfile -File $env:USERPROFILE\.ollama\preload-codigo.ps1
ollama ps
curl.exe -s http://127.0.0.1:11434/api/tags
curl.exe -s http://127.0.0.1:11434/v1/models
```

`ollama ps` debe mostrar `codigo` cargado. En VS Code, con la extensión Ollama, el selector ofrece ese nombre tras refrescar. Continue lee `%USERPROFILE%\.continue\config.yaml` y usa el mismo bloque `model: codigo` del puesto Linux.

En los dos puestos, cambiar de tag es editar el `FROM`, repetir `ollama create codigo -f Modelfile` y precargar de nuevo. El editor sigue pidiendo `codigo`.

## Glosario

| Término | En este documento |
| --- | --- |
| Daemon | Proceso `ollama serve` que escucha en el puerto 11434. En Linux lo supervisa `ollama.service`. En Windows 11 lo arranca la app de la bandeja. |
| Tag | Nombre descargable de un modelo, con sufijo de versión (`qwen3.6` o `qwen3.6:latest`). |
| Alias | Nombre local (`codigo`) creado con `ollama cp` o `ollama create`, estable para el editor. |
| Manifiesto | Fichero que asocia un tag con las capas de `blobs`. |
| Blob | Capa del modelo en disco, compartible entre tags. |
| `keep_alive` | Tiempo que el modelo sigue cargado tras la última petición. `-1` lo deja sin vencimiento. |
| Precarga | Petición vacía que sube el modelo a memoria antes de que el editor pregunte. |
| Contexto (`num_ctx`) | Tokens que el modelo tiene en cuenta en una petición. Crece con la ventana y con el paralelismo. |
| VRAM | Memoria de la GPU. Con `100% GPU` en `ollama ps`, el modelo vive ahí. |
| MoE | Mezcla de expertos. Todos los parámetros ocupan memoria y solo unos se activan en cada token. |
| API nativa | Rutas bajo `http://127.0.0.1:11434/api/`. |
| API compatible | Rutas bajo `http://127.0.0.1:11434/v1/`, el dialecto de OpenAI. |
| Drop-in | En Linux, fragmento de systemd (`systemctl edit`) que añade variables sin reescribir la unidad del paquete. En Windows 11 esas variables son de la cuenta. |
