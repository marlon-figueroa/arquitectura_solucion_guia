---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Linux · systemd</p>
<p class="portada-titulo">Qué es un servicio<br>en Linux</p>
<p class="portada-caso">Unidades .service y systemctl</p>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Definición de un servicio en un Linux actual: el proceso de larga duración, la unidad que lo supervisa y los comandos para arrancarlo, detenerlo y dejarlo listo en el próximo arranque.</p>
<ul class="portada-lista">
<li>Servicio, daemon y unidad</li>
<li>Partes de la unidad y cómo manejarla</li>
<li>Ejemplo, estados y buenas prácticas</li>
</ul>
<p class="portada-nota">Documento didáctico. Los nombres de unidades de ejemplo no corresponden a un paquete real.</p>
</div>
</section>

# Qué es un servicio en Linux

Un servicio, en un Linux actual, es un programa que el sistema arranca, vigila y puede reiniciar sin que una persona lo lance desde una terminal. El estándar de facto para hacerlo es **systemd**: el primer proceso del arranque y el gestor de esas unidades.

Este texto define el término, lo distingue del daemon y muestra la unidad `.service` mínima con la que se opera en RHEL, Debian, Ubuntu y distribuciones afines. No compara en detalle el init de System V, no trata a Kubernetes como orquestador y no sustituye el manual de `journald`.

## Qué es un servicio

Un servicio es trabajo que el sistema debe mantener en marcha. Atiende peticiones, escucha un puerto, procesa una cola o espera un evento. No es un comando que el operador escribe, espera y cierra.

Tres rasgos lo separan de un programa interactivo:

- **Dura.** Sigue vivo después de que quien lo arrancó cierra la sesión.
- **Tiene dueño de ciclo de vida.** Alguien decide cuándo empieza, cuándo para y qué pasa si se cae. En Linux actual ese dueño es systemd.
- **Se puede recuperar.** Si el proceso muere, la política de la unidad puede volver a lanzarlo. Un programa de terminal no hace eso solo.

El servicio no es el archivo binario. El binario es el programa. El servicio es la declaración de cómo debe correr ese programa dentro del sistema: con qué usuario, después de qué, y si debe quedar habilitado para el próximo arranque.

## Daemon

Un **daemon** es un proceso que trabaja en segundo plano. Se despega de la terminal: no lee el teclado de una sesión ni escribe su salida principal en esa pantalla. Los servidores web, las bases de datos y los agentes de monitoreo suelen ser daemons.

Servicio y daemon no son sinónimos, aunque a menudo coinciden.

- El daemon es el proceso.
- El servicio es la unidad que lo arranca y lo supervisa.

Hay servicios que no son un daemon clásico. Una unidad `Type=oneshot` ejecuta una tarea y termina: preparar un directorio, aplicar una regla, esperar a que la red esté lista. No se queda escuchando. Sigue siendo un servicio porque systemd la ordena en el arranque.

El daemon, por su parte, puede existir sin una unidad bien hecha: alguien lo lanzó con `nohup` o dentro de una sesión. Entonces el sistema no sabe reiniciarlo, ni ordenarlo respecto de la red, ni apagarlo con el resto de la máquina. La unidad `.service` es lo que convierte ese proceso en un servicio del sistema.

## systemd

**systemd** es el proceso número 1. El núcleo lo arranca y, a partir de ahí, systemd arranca el resto. No solo lanza servicios: también monta sistemas de archivos, abre sockets, crea temporizadores y agrupa los procesos en cgroups para poder pararlos juntos.

La pieza que el administrador toca a diario es la **unidad** (unit). Una unidad es un archivo de texto con un tipo. Los tipos más visibles son:

| Tipo | Para qué sirve |
| --- | --- |
| `.service` | Arranca y supervisa un proceso o una tarea corta. |
| `.socket` | Abre un enchufe y puede despertar al servicio cuando llega tráfico. |
| `.timer` | Dispara un servicio en un horario, como un cron integrado. |
| `.target` | Agrupa otras unidades. No ejecuta un programa. `multi-user.target` es el punto de arranque habitual de un servidor. |

El comando de operación es `systemctl`. El registro de lo que el servicio escribe es `journalctl`. Con esos dos se responde casi todo: ¿está vivo?, ¿arrancará solo?, ¿por qué falló?

El recorrido del arranque, reducido a este tema, es este:

1. El núcleo entrega el control a systemd.
2. systemd activa el target de arranque, en un servidor casi siempre `multi-user.target`.
3. Ese target arrastra las unidades que lo piden, entre ellas los `.service` habilitados.
4. Cada unidad `.service` lanza su `ExecStart` y vigila el proceso resultante.

## La unidad .service

El archivo suele vivir en uno de estos sitios:

- `/usr/lib/systemd/system/` (o `/lib/systemd/system/`): lo instala el paquete. No se edita a mano.
- `/etc/systemd/system/`: lo pone el administrador. Aquí va un servicio propio y también el override de uno empaquetado.

Si el mismo nombre existe en los dos, gana `/etc`. Un cambio parcial, sin copiar el archivo entero, se hace con `systemctl edit`: systemd guarda un fragmento en `/etc/systemd/system/nombre.service.d/`.

Una unidad tiene hasta tres bloques.

**`[Unit]`** dice qué es y de qué depende. Lo mínimo es `Description`. Las dependencias van aquí, no en `[Service]`.

**`[Service]`** dice cómo corre. Las directivas que bastan para un servicio propio son:

| Directiva | Qué fija |
| --- | --- |
| `ExecStart=` | Programa y argumentos. Ruta absoluta. |
| `Type=` | Cómo sabe systemd que ya arrancó. `simple` vale cuando el proceso no se demoniza solo. `notify` vale cuando el programa avisa. `oneshot` vale para una tarea que termina. |
| `User=` y `Group=` | Con qué cuenta corre. No tiene por qué ser root. |
| `Restart=` | Qué hacer si sale. `on-failure` vuelve a lanzarlo cuando termina con error. |

**`[Install]`** dice en qué target queda enganchado al habilitarlo. `WantedBy=multi-user.target` es lo habitual en un servidor: el servicio se activa al llegar al modo multiusuario, no en una sesión gráfica.

`Type=forking` es el de los daemons viejos que se duplican y dejan al padre morir. Si el programa no hace eso, no lo uses: systemd creerá que arrancó cuando en realidad perdió al proceso.

## Partes de la unidad

Cada bloque responde una pregunta distinta. `[Unit]` dice quién es y con quién se relaciona. `[Service]` dice cómo nace, cómo vive y cómo muere el proceso. `[Install]` dice cómo queda enganchado al arranque cuando alguien lo habilita. Lo que no está en el archivo no lo inventa systemd: si no hay `ExecStop=`, para el proceso principal con una señal.

### Bloque Unit

| Directiva | Qué hace |
| --- | --- |
| `Description=` | Una línea para `systemctl status` y para el índice de unidades. No cambia el comportamiento. |
| `Documentation=` | URLs o páginas de manual. `systemctl status` las muestra para quien tiene que leer antes de tocar. |
| `After=` | Orden. Esta unidad espera a que la otra haya arrancado. No la enciende. |
| `Before=` | La inversa: esta unidad arranca antes que la nombrada. |
| `Wants=` | Pide arrancar la otra. Si esa falla, esta sigue. |
| `Requires=` | También la pide. Si esa falla o se detiene, esta se detiene. |
| `Conflicts=` | No pueden estar activas a la vez. Activar una detiene la otra. |

`Description=` es el nombre humano. El nombre de archivo (`ejemplo-api.service`) es el nombre con el que se opera. Conviene que coincidan en el sentido, no hace falta que sean la misma frase.

### Bloque Service

Aquí está el proceso.

| Directiva | Qué hace |
| --- | --- |
| `Type=` | Cómo entiende systemd que el arranque terminó. |
| `ExecStartPre=` | Comando previo. Si falla, no se llega a `ExecStart=`. Sirve para crear un directorio o comprobar un archivo. |
| `ExecStart=` | El programa principal. Ruta absoluta. Puede repetirse en `oneshot`; en `simple` hay uno. |
| `ExecReload=` | Qué correr cuando llega `systemctl reload`. Si no existe, el reload no tiene efecto útil. |
| `ExecStop=` | Cómo parar con orden. Si se omite, systemd envía `SIGTERM` al proceso principal y, pasado un tiempo, `SIGKILL`. |
| `User=` y `Group=` | Cuenta del proceso. El root solo hace falta cuando el programa lo exige. |
| `WorkingDirectory=` | Directorio de trabajo. Los caminos relativos del programa salen de aquí. |
| `Environment=` | Una variable. Se puede repetir. |
| `EnvironmentFile=` | Archivo de variables. Un secreto no va en la unidad que se versiona; va en este archivo, con permisos estrechos. |
| `Restart=` | Política si el proceso sale. |
| `RestartSec=` | Espera antes de volver a lanzarlo. |

`Type=` cambia el significado de “ya arrancó”:

| Valor | Cuándo usarlo |
| --- | --- |
| `simple` | El proceso de `ExecStart=` es el servicio y no se demoniza. Es el caso común. |
| `exec` | Igual, pero systemd espera a que `exec` haya sustituido al proceso. Evita marcar activo si el binario ni siquiera existe. |
| `notify` | El programa avisa a systemd con `sd_notify` cuando ya atiende. Hasta ese aviso sigue en `activating`. |
| `forking` | El programa hace `fork`, el padre termina y el hijo queda. Hace falta `PIDFile=` para saber cuál es el hijo. |
| `oneshot` | Una tarea que termina. Puede quedar `active (exited)` si `RemainAfterExit=yes`. |
| `idle` | Como `simple`, pero espera a que se vacíe la cola de arranque. Útil para no competir con el boot. |

`Restart=` no es un reinicio del sistema. Es la reacción al código de salida del proceso:

| Valor | Cuándo relanza |
| --- | --- |
| `no` | Nunca. Es el valor por defecto. |
| `on-failure` | Si sale con error, por señal, o por tiempo de espera agotado. |
| `on-abnormal` | Señal, tiempo agotado o watchdog. Un código de salida distinto de cero no basta. |
| `on-success` | Solo si sale con código cero. |
| `always` | Siempre que el proceso termine, también con éxito. |
| `on-watchdog` | Solo si falló el aviso periódico del watchdog. |

`StartLimitIntervalSec=` y `StartLimitBurst=` cortan un bucle: si el proceso muere cinco veces en diez segundos, systemd deja de reintentar y marca la unidad `failed`. Sin ese tope, `Restart=` puede quemar CPU toda la noche.

### Bloque Install

Este bloque no arranca nada por sí solo. `systemctl enable` lo lee y crea enlaces.

| Directiva | Qué hace |
| --- | --- |
| `WantedBy=` | Al habilitar, se crea un enlace en `nombre.target.wants/` hacia esta unidad. `multi-user.target` es el de un servidor. |
| `RequiredBy=` | Igual, pero el enlace queda en `.requires/`. El target pasa a depender de esta unidad. |
| `Alias=` | Otro nombre para la misma unidad. `enable` también crea ese alias. |
| `Also=` | Al habilitar o deshabilitar esta, hacer lo mismo con las unidades nombradas. |

El enlace no es una copia del archivo. Es un puntero. Borrarlo a mano equivale a `disable`, pero el comando deja el estado coherente y es el que hay que usar.

## Cómo se maneja en el sistema

El sistema operativo no “abre” el servicio como un programa de escritorio. Lo nombra, lee su unidad, lo activa o lo para, y deja rastro en el journal. El administrador entra por `systemctl`. El proceso, si llega a existir, es hijo de systemd y vive en el cgroup de esa unidad.

Hay dos ámbitos. El **sistema** (`systemctl` sin más, con privilegios) arranca servicios de la máquina: red, base de datos, la API de este ejemplo. El **usuario** (`systemctl --user`) arranca servicios de una sesión, cuando ese usuario tiene una instancia de systemd propia. Un servidor casi siempre usa el ámbito de sistema. Los comandos de abajo son de ese ámbito.

### Encontrarlo y leerlo

```bash
systemctl list-units --type=service --all
systemctl list-unit-files --type=service
systemctl cat ejemplo-api.service
systemctl status ejemplo-api.service
```

`list-units` muestra lo que está cargado en memoria, con su estado de ahora. `list-unit-files` muestra los archivos instalados y si están habilitados, aunque no corran. `cat` imprime la unidad ya mezclada: el archivo del paquete más los drop-in de `/etc`. Esa es la definición que systemd usa. `status` añade el PID, el cgroup y las últimas líneas del registro.

`systemctl show ejemplo-api.service -p User -p ExecStart -p FragmentPath` sirve cuando hace falta un solo dato, sin la prosa de `status`. `FragmentPath` dice qué archivo manda.

### Arrancarlo, pararlo y recargar

| Acción | Comando | Efecto |
| --- | --- | --- |
| Poner en marcha | `sudo systemctl start ejemplo-api.service` | Ejecuta `ExecStart=`. No toca el próximo boot. |
| Parar | `sudo systemctl stop ejemplo-api.service` | Ejecuta `ExecStop=` o mata el proceso. Sigue habilitado si lo estaba. |
| Reiniciar | `sudo systemctl restart ejemplo-api.service` | Para y vuelve a arrancar. Corta las conexiones en curso. |
| Recargar | `sudo systemctl reload ejemplo-api.service` | Pide al proceso que relea su configuración, si hay `ExecReload=`. No mata el PID. |
| Recargar o reiniciar | `sudo systemctl reload-or-restart ejemplo-api.service` | Reload si la unidad lo define; si no, restart. |
| Reiniciar solo si corre | `sudo systemctl try-restart ejemplo-api.service` | No lo arranca si estaba parado. |

`reload` y `restart` no son intercambiables. El primero conserva el proceso cuando el programa sabe reabrir su configuración. El segundo siempre lo sustituye. Si la unidad no tiene `ExecReload=`, `reload` falla: no hay que inventar un reinicio silencioso.

Después de editar el archivo de la unidad hace falta `sudo systemctl daemon-reload` antes del `restart`. Sin eso, systemd sigue usando la definición anterior, la que ya tenía cargada.

### Dejarlo en el arranque

| Acción | Comando | Efecto |
| --- | --- | --- |
| Habilitar | `sudo systemctl enable ejemplo-api.service` | Crea el enlace del `[Install]`. No lo arranca ahora. |
| Habilitar y arrancar | `sudo systemctl enable --now ejemplo-api.service` | Las dos cosas. |
| Deshabilitar | `sudo systemctl disable ejemplo-api.service` | Quita el enlace. Si estaba corriendo, sigue hasta un `stop` o un reinicio de la máquina. |
| Deshabilitar y parar | `sudo systemctl disable --now ejemplo-api.service` | Quita el enlace y lo para. |
| Enmascarar | `sudo systemctl mask ejemplo-api.service` | Apunta el nombre a `/dev/null`. Ni el boot ni un `start` manual pueden levantarlo. |
| Desenmascarar | `sudo systemctl unmask ejemplo-api.service` | Devuelve el archivo real. |

`disable` es “no lo pidas al arrancar”. `mask` es “ni lo intentes”. Hace falta cuando otra unidad lo arrastra con `Wants=` o `Requires=` y un `disable` no basta, porque ese arrastre no mira el enlace de `[Install]`.

Al apagar la máquina, systemd para los servicios en el orden inverso al arranque. Una unidad con `After=red` se detiene antes que la red. Por eso un `ExecStop=` corto importa: el apagado espera, pero no espera para siempre.

### Saber si está bien

```bash
systemctl is-active ejemplo-api.service
systemctl is-enabled ejemplo-api.service
systemctl is-failed ejemplo-api.service
systemctl --failed --type=service
journalctl -u ejemplo-api.service -b --no-pager
journalctl -u ejemplo-api.service -p err -n 20 --no-pager
```

`is-active` responde `active`, `inactive`, `failed` o `activating`, y nada más. Sirve para un script. `is-enabled` responde `enabled`, `disabled`, `static` o `masked`. `--failed` lista los que hay que mirar en toda la máquina, no uno solo.

El journal es el cuaderno del servicio. `-u` lo filtra por unidad. `-b` limita al arranque actual. `-p err` deja solo lo grave. `-f` sigue el registro en vivo, como `tail -f`, hasta que se interrumpe. Con `Type=simple`, la salida estándar y la de error del proceso caen ahí aunque el programa no abra un archivo de log.

Si quedó `failed`, el ciclo de recuperación es: leer `status` y el journal, corregir la causa, y entonces `sudo systemctl reset-failed ejemplo-api.service` antes de un `start` nuevo. `reset-failed` limpia el estado de fallo; no arregla el programa.

## Estados y arranque

Hay dos preguntas distintas y systemd las responde con dos ejes.

**¿Está corriendo ahora?** Es el estado de actividad.

| Estado | Significado |
| --- | --- |
| `active` | La unidad está en marcha. En un `simple`, el proceso principal vive. |
| `inactive` | Está parada. |
| `failed` | Intentó arrancar o el proceso murió de un modo que la política trata como fallo. |
| `activating` | Todavía está arrancando. |

**¿Arrancará solo en el próximo boot?** Es el estado de instalación.

| Estado | Significado |
| --- | --- |
| `enabled` | Hay un enlace desde el target hacia esta unidad. Al arrancar, systemd la incluye. |
| `disabled` | No hay ese enlace. Se puede arrancar a mano, pero el boot no la pide. |
| `static` | La unidad existe pero no tiene `[Install]`. Otra unidad puede arrastrarla; `enable` no tiene a qué engancharla. |

Un servicio puede estar `enabled` y, en este momento, `inactive`: está previsto para el próximo arranque, pero nadie lo ha iniciado todavía. También puede estar `active` y `disabled`: corre porque alguien hizo `start`, y un reinicio de la máquina no lo devolverá.

Los comandos siguen esa separación:

```bash
systemctl status ejemplo-api.service
sudo systemctl start ejemplo-api.service
sudo systemctl stop ejemplo-api.service
sudo systemctl restart ejemplo-api.service
sudo systemctl enable ejemplo-api.service
sudo systemctl disable ejemplo-api.service
sudo systemctl enable --now ejemplo-api.service
```

`enable` solo prepara el próximo arranque. `start` solo afecta la sesión actual. `enable --now` hace las dos cosas. `status` muestra el estado, el PID, las últimas líneas del registro y si la unidad está habilitada.

## Dependencias

El orden y la necesidad no son lo mismo.

- `After=` fija el orden: esta unidad espera a que la otra haya arrancado (o haya terminado, si es `oneshot`). No la arranca.
- `Wants=` pide que la otra arranque, pero si esa falla, esta sigue.
- `Requires=` también la pide, y si esa falla o se detiene, esta se detiene.

Para un servicio que abre un puerto, el patrón habitual es esperar a que la red esté configurada, sin convertir un fallo de red en una caída en cadena:

```ini
[Unit]
After=network-online.target
Wants=network-online.target
```

`After=network.target` solo promete que el subsistema de red ya está arriba, no que haya una ruta usable. Por eso el target de “red en línea” es el que corresponde cuando el programa necesita salir o escuchar de verdad.

Una cadena corta se lee así: el target multiusuario quiere la red en línea; la red en línea quiere este servicio; este servicio arranca su proceso solo después de esa red. Si se usa `Wants=` y no `Requires=`, un problema de red no apaga el resto de la máquina.

## Ejemplo

La unidad siguiente no pertenece a una distribución. Describe una API ficticia cuyo binario ya está instalado en `/usr/local/bin/ejemplo-api` y cuya cuenta `ejemplo` ya existe.

Archivo `/etc/systemd/system/ejemplo-api.service`:

```ini
[Unit]
Description=API de ejemplo
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=ejemplo
Group=ejemplo
WorkingDirectory=/var/lib/ejemplo-api
EnvironmentFile=/etc/ejemplo-api.env
ExecStartPre=/usr/bin/install -d -o ejemplo -g ejemplo /var/lib/ejemplo-api
ExecStart=/usr/local/bin/ejemplo-api
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure
RestartSec=5
StartLimitIntervalSec=30
StartLimitBurst=5

[Install]
WantedBy=multi-user.target
```

Después de crear o editar el archivo, systemd no lo relee solo. La secuencia es:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now ejemplo-api.service
systemctl status ejemplo-api.service
journalctl -u ejemplo-api.service -n 50 --no-pager
```

`daemon-reload` vuelve a leer las unidades. `enable --now` crea el enlace en el target y arranca el proceso. `status` confirma `active (running)` y `enabled`. `journalctl -u` muestra lo que el proceso escribió en la salida estándar y en la salida de error: con `Type=simple`, esas salidas van al journal, no a una terminal. `ExecStartPre=` prepara el directorio de datos. `EnvironmentFile=` inyecta la configuración. `ExecReload=` hace que `systemctl reload` envíe `SIGHUP` al PID principal, que systemd guarda en `$MAINPID`. Si el proceso muere cinco veces en treinta segundos, `StartLimitBurst=` lo deja en `failed` en lugar de reintentar sin fin.

Para pararlo sin quitarlo del próximo arranque basta `sudo systemctl stop ejemplo-api.service`. Para que además no vuelva en el boot, `sudo systemctl disable --now ejemplo-api.service`.

## Buenas prácticas

**No correr como root si el programa no lo necesita.** `User=` y `Group=` limitan el daño si el proceso se compromete. Los puertos por debajo de 1024 pueden exigirlo; el resto, no.

**Reiniciar solo el fallo, no el éxito.** `Restart=on-failure` cubre caídas. `Restart=always` también relanza un proceso que terminó a propósito con código cero, y eso suele esconder un diseño que ya no quiere seguir vivo. `RestartSec=` evita un bucle apretado cuando el programa muere al instante.

**No editar la unidad del paquete.** Una actualización la pisa. El cambio local va en `/etc/systemd/system/` o en un drop-in de `systemctl edit`. Después, siempre `daemon-reload`.

**Comprobar la unidad antes de habilitarla.** `systemd-analyze verify ejemplo-api.service` señala directivas dudosas. `systemd-analyze blame` enseña qué unidades retrasan el arranque cuando el boot se alarga.

**Un proceso principal, claro.** `Type=simple` y una ruta absoluta en `ExecStart=` evitan adivinar cuál es el PID. Si el programa escribe un archivo PID y se demoniza, hay que declararlo; si no lo hace, no finjas `forking`.

## Glosario

| Término | En este documento |
| --- | --- |
| Servicio | Unidad que el sistema arranca y supervisa. No es el binario suelto. |
| Daemon | Proceso en segundo plano, despegado de una terminal. |
| Unidad | Archivo de systemd que describe un recurso: servicio, socket, timer o target. |
| Target | Agrupación de unidades. `multi-user.target` es el arranque normal de un servidor. |
| Habilitar | `enable`: dejar la unidad enganchada al target para el próximo boot. |
| Activar | `start`: ponerla en marcha ahora. |
| Activación por socket | systemd abre el enchufe y arranca el servicio cuando llega la primera conexión. |
| cgroup | Grupo de procesos de la unidad. Al pararla, systemd puede cerrar todo lo que ella creó. |
