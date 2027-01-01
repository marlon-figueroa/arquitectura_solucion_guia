---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Linux · Bash</p>
<p class="portada-titulo">Bash</p>
<p class="portada-caso">Programación, operación y 50 prácticas</p>
<div class="portada-capas">
<p><span>Fundamentos</span>Shell, expansión y control</p>
<p><span>Operación</span>Archivos, mantenimiento e instalación</p>
<p><span>Laboratorio</span>50 prácticas con solución</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Manual para programar en Bash con criterio de operación: scripts que limpian, ordenan, mantienen, instalan, auditan y vigilan un entorno de laboratorio, con diagramas y cincuenta prácticas resueltas.</p>
<ul class="portada-lista">
<li>Fundamentos, control y anatomía de un script robusto</li>
<li>Archivos, backups, instalación, seguridad local y monitoreo</li>
<li>Cincuenta prácticas de laboratorio con criterio y solución</li>
</ul>
<p class="portada-nota">Documento didáctico. Los nombres de archivos, hosts y rutas de ejemplo no corresponden a un sistema real. Las prácticas se ejecutan en un directorio de laboratorio.</p>
</div>
</section>

# Bash

**Bash** (Bourne Again SHell) es el intérprete de comandos de la mayoría de las terminales Linux y el lenguaje con el que se automatiza la operación diaria: inventariar un árbol, rotar un log, comprobar un disco, instalar una herramienta o vigilar un proceso. Lee una línea, la parte en palabras, expande variables y comodines, lanza el programa y recoge su código de salida.

Este texto es un manual de programador. Cubre Bash 4 o posterior en Linux y en macOS con un Bash actualizado. Distingue lo que es de Bash y lo que también entiende un `sh` POSIX. El laboratorio de las prácticas trabaja sobre un directorio propio, nunca sobre rutas reales del sistema. La seguridad que se practica es local y defensiva: permisos, integridad, secretos fuera del script y auditoría de lectura.

En macOS el Bash del sistema suele ser la versión 3.2. Los arrays asociativos y algunas expansiones piden Bash 4 o 5, instalable con Homebrew. Comprueba la versión con `bash --version`. Donde un comando GNU y el de BSD no coinciden, la guía lo indica.

## Qué es Bash

Un **shell** es el programa que interpreta lo que escribes y lo convierte en procesos. Bash puede usarse de forma interactiva, cuando espera el siguiente comando, o de forma no interactiva, cuando lee un archivo.

Tres rasgos lo definen en el día a día:

- **Es un lenguaje y un lanzador.** `ls` no es una palabra de Bash: es un programa. Bash lo busca, lo arranca y espera. `if`, `for` y `[[ ]]` sí pertenecen al lenguaje.
- **Expande antes de ejecutar.** `$HOME`, `*.log` y `$(date)` se resuelven antes de que el comando vea sus argumentos.
- **Encadena procesos.** Una tubería, una redirección y un código de salida permiten componer herramientas pequeñas.

Bash desciende del shell de Bourne (`sh`). Un script que empieza por `#!/bin/sh` debe limitarse a POSIX. Un script que empieza por `#!/usr/bin/env bash` puede usar `[[ ]]`, arrays y `local`.

## Shell interactivo y script

En una sesión interactiva, Bash muestra un prompt, lee lo que tecleas y ejecuta. El historial, el completado con tabulador y el alias viven en ese modo. Un **script** es un archivo de texto que Bash lee de arriba abajo, sin prompt.

El archivo empieza por el **shebang**: la línea `#!` que indica qué intérprete debe usarlo.

```bash
#!/usr/bin/env bash
```

`/usr/bin/env bash` busca `bash` en el `PATH`. El shebang solo cuenta cuando el archivo se ejecuta como programa (`./informe.sh`). Si lo lanzas con `bash informe.sh`, el intérprete ya está elegido y la primera línea es un comentario.

Un script no interactivo no carga `~/.bashrc` por defecto. Las variables, funciones y alias de tu sesión no están ahí salvo que el script las defina o las herede del entorno.

## Comandos, PATH y ayuda

Un comando simple tiene la forma `nombre argumento argumento`. Bash busca `nombre` en este orden: alias, función, builtin del propio shell, y después un ejecutable en los directorios de `PATH`.

```bash
echo "$PATH"
type ls
type cd
command -v bash
```

`type` dice si el nombre es un builtin, una función o un archivo. `command -v` imprime la ruta del ejecutable y es más fiable que `which` dentro de un script.

| Recurso | Qué ofrece |
| --- | --- |
| `help cd` | Ayuda de un builtin de Bash. |
| `man bash` | Manual completo del shell. |
| `ls --help` | Resumen corto de muchos programas GNU. |

Los comentarios empiezan por `#`. Varios comandos en la misma línea se separan con `;`.

## Variables y entorno

### Asignación y lectura

Una variable de shell guarda una cadena. Se asigna sin espacios alrededor del `=` y se lee con `$nombre` o `${nombre}`.

```bash
curso="Bash"
echo "$curso"
echo "${curso}"
```

Las llaves evitan ambigüedad: `${curso}es` no es lo mismo que `$cursoes`. Por convención, las variables de entorno van en mayúsculas (`HOME`, `PATH`) y las del script en minúsculas. `n=3` guarda el carácter `3`; la aritmética se hace con `$(( ))`. Para borrar una variable: `unset curso`.

Valores por defecto útiles en scripts:

| Expansión | Resultado |
| --- | --- |
| `${var:-valor}` | `valor` si `var` está vacía o no definida. |
| `${var:=valor}` | Asigna `valor` si `var` está vacía. |
| `${var:?mensaje}` | Aborta con `mensaje` si `var` está vacía. |
| `${#var}` | Longitud de la cadena. |
| `${var#prefijo}` | Quita el prefijo más corto. |
| `${var%sufijo}` | Quita el sufijo más corto. |

### Entorno y export

El **entorno** es el conjunto de variables que un proceso hereda de su padre. `export NOMBRE=valor` marca la variable para que los procesos hijos la reciban.

```bash
export APP_ENTORNO=laboratorio
bash -c 'echo "$APP_ENTORNO"'
```

Una asignación delante del comando vale solo para ese proceso: `LANG=C sort lista.txt`. Un script de operación no debe depender de alias ni de funciones definidas en la sesión interactiva.

### Parámetros especiales

| Parámetro | Significado |
| --- | --- |
| `$0` | Nombre del script o del shell. |
| `$1` … `$9` | Argumentos posicionales. `${10}` a partir del décimo. |
| `$#` | Cantidad de argumentos. |
| `$@` | Todos los argumentos, cada uno como palabra propia si va entre comillas. |
| `$*` | Todos los argumentos, unidos. |
| `$?` | Código de salida del último comando. |
| `$$` | PID del shell actual. |
| `$!` | PID del último proceso lanzado en segundo plano. |

En un script, `"$@"` es la forma correcta de reenviar los argumentos.

## Comillas y expansión

### Comillas simples y dobles

- Sin comillas, Bash parte por espacios y expande comodines.
- Entre comillas dobles, se expanden `$variable`, `$(comando)` y `$((expresión))`.
- Entre comillas simples, todo es literal.

```bash
nombre="Ana Pérez"
echo $nombre
echo "$nombre"
echo '$nombre'
```

**Toda expansión de variable va entre comillas dobles**, salvo que quieras partirla a propósito. Un nombre de archivo con espacios se rompe si escribes `$archivo` sin comillas.

### Orden de expansión

Bash no ejecuta la línea tal como la escribes. Primero transforma el texto.

<figure>
<img src="../diagramas/export/bash-expansion.svg" alt="Orden de expansión de una línea en Bash">
<figcaption>Figura 1. Orden simplificado de expansión. Las llaves y la tilde ocurren antes que las variables; el globbing, después de partir palabras. Fuente: <code>diagramas/mermaid/bash/expansion.mmd</code>.</figcaption>
</figure>

La **expansión de llaves** genera cadenas sin mirar el disco: `{a,b,c}` y `{1..5}`. El **globbing** sí mira el disco: `*`, `?` y `[abc]`. Si ningún nombre coincide, Bash deja el patrón literal, salvo `shopt -s nullglob`. Un patrón entre comillas no se expande.

```bash
echo informe-{enero,febrero}.txt
mkdir -p copia/{bin,etc,var}
shopt -s nullglob
for archivo in *.md; do
  echo "$archivo"
done
```

`~` al principio de una palabra se sustituye por el directorio personal.

## Redirección y tuberías

| Descriptor | Nombre | Uso habitual |
| --- | --- | --- |
| 0 | Entrada estándar (`stdin`) | Lo que el programa lee. |
| 1 | Salida estándar (`stdout`) | El resultado. |
| 2 | Salida de error (`stderr`) | Avisos y fallos. |

```bash
ls /tmp > lista.txt
ls /no-existe 2> errores.txt
ls /tmp /no-existe > todo.txt 2>&1
echo "añadido" >> lista.txt
```

`>` crea o trunca. `>>` añade. En `2>&1` el orden importa: primero se redirige la salida, después se copia el descriptor.

La **tubería** `|` conecta la salida de un comando con la entrada del siguiente. Cada tramo corre en un proceso. El código de salida de la tubería es el del último comando, salvo `pipefail`.

```bash
ps aux | grep bash | wc -l
comando | tee registro.txt
```

Un script de operación escribe el resultado útil por `stdout` y el diagnóstico por `stderr`. Así se puede redirigir el informe sin perder los errores.

## Códigos de salida

Cero significa éxito. Cualquier otro valor significa fallo.

```bash
grep -q bash /etc/shells
echo "$?"
mkdir -p salida && echo "directorio listo"
cd /ruta/inexistente || echo "no se pudo entrar"
```

Convención útil en scripts de operación:

| Código | Uso habitual |
| --- | --- |
| 0 | Éxito. |
| 1 | Error general o validación. |
| 2 | Uso incorrecto de argumentos. |
| 3 | Recurso ocupado, por ejemplo un lock. |

`exit 0` termina con éxito. Si el script acaba sin `exit`, el código es el del último comando.

## El primer script

```bash
#!/usr/bin/env bash
# saludo.sh — imprime un saludo con la fecha.

fecha="$(date +%F)"
echo "Hola, ${USER}. Hoy es ${fecha}."
```

```bash
chmod +x saludo.sh
./saludo.sh
```

`./` indica el directorio actual. También puedes lanzarlo con `bash saludo.sh`. Conviene guardar los scripts en `~/bin` y añadir ese directorio al `PATH`.

## Pruebas y condiciones

### test, [ ] y [[ ]]

Una condición es un comando que termina en 0 (verdadero) o en otro código (falso). `[[ ]]` es de Bash: no parte palabras, admite `&&` y `||` dentro, y permite patrones.

```bash
archivo="notas.txt"
[[ -f "$archivo" ]]
[[ -d /tmp ]]
[[ -n "$archivo" ]]
[[ "$archivo" == *.txt ]]
[[ 3 -lt 10 ]]
```

| Prueba | Verdadero si |
| --- | --- |
| `-e ruta` | La ruta existe. |
| `-f ruta` | Existe y es un archivo regular. |
| `-d ruta` | Existe y es un directorio. |
| `-r`, `-w`, `-x` | Hay permiso de lectura, escritura o ejecución. |
| `-s ruta` | Existe y no está vacío. |
| `-L ruta` | Es un enlace simbólico. |

Pruebas de cadena: `-z`, `-n`, `==`, `!=`. Pruebas numéricas: `-eq`, `-ne`, `-lt`, `-le`, `-gt`, `-ge`. Dentro de `[ ]` los espacios son obligatorios.

### if, elif y else

```bash
if [[ -f "$archivo" ]]; then
  echo "existe"
elif [[ -d "$archivo" ]]; then
  echo "es un directorio"
else
  echo "no está"
fi
```

La condición puede ser cualquier comando:

```bash
if grep -q '^root:' /etc/passwd; then
  echo "hay cuenta root"
fi
```

### case

```bash
accion="${1:-}"
case "$accion" in
  start) echo "arrancar" ;;
  stop|halt) echo "parar" ;;
  *)
    echo "uso: $0 start|stop" >&2
    exit 2
    ;;
esac
```

Los patrones de `case` son de globbing, no de expresión regular.

## Bucles

### for

```bash
for color in rojo verde azul; do
  echo "$color"
done

for ((i = 1; i <= 5; i++)); do
  echo "$i"
done
```

Para recorrer las líneas de un archivo, `while read` es más seguro que `for linea in $(cat archivo)`.

### while y until

```bash
n=1
while [[ "$n" -le 3 ]]; do
  echo "$n"
  n=$((n + 1))
done

while IFS= read -r linea; do
  echo "$linea"
done < lista.txt
```

`IFS=` evita recortar espacios. `-r` impide que la barra invertida se interprete como escape. Para nombres con cualquier carácter:

```bash
while IFS= read -r -d '' archivo; do
  echo "$archivo"
done < <(find . -type f -print0)
```

### break, continue y select

`break` sale del bucle. `continue` salta a la siguiente vuelta. `select` muestra un menú interactivo; un script sin terminal no debe depender de él.

## Funciones

```bash
saludar() {
  local quien="${1:-mundo}"
  echo "Hola, ${quien}"
}

saludar "Ana"
```

`local` limita la variable al cuerpo de la función. `return` termina con un código de 0 a 255. El texto se imprime y quien llama lo captura:

```bash
ruta_datos() {
  echo "/var/tmp/laboratorio"
}

destino="$(ruta_datos)"
```

Un script mantenible declara funciones cortas (`uso`, `morir`, `anotar`, `main`) y llama a `main "$@"` al final.

## Arrays

```bash
colores=(rojo verde azul)
echo "${colores[0]}"
echo "${#colores[@]}"
colores+=(amarillo)

for color in "${colores[@]}"; do
  echo "$color"
done
```

Los arrays asociativos piden Bash 4 y `declare -A`:

```bash
declare -A puertos
puertos[http]=80
puertos[https]=443
for clave in "${!puertos[@]}"; do
  echo "$clave -> ${puertos[$clave]}"
done
```

## Sustitución, aritmética y here-docs

```bash
hoy="$(date +%F)"
n_archivos="$(find . -type f | wc -l)"
echo $((7 + 3))
```

La división de `$(( ))` es entera. Un **here-document** pasa un bloque de texto a la entrada de un comando. Con `<<'EOF'` no hay expansión.

## Opciones estrictas

```bash
set -euo pipefail
```

| Opción | Efecto |
| --- | --- |
| `-e` | El script termina si un comando falla. |
| `-u` | Usar una variable no definida es un error. |
| `-o pipefail` | La tubería falla si falla cualquier tramo. |

`-e` no aborta dentro de `if comando`, ni en `comando || otro`. `grep` sin coincidencias debe tratarse a propósito. `-u` obliga a `"${1:-}"` cuando el argumento puede faltar. Estas opciones son una red, no un diseño.

## trap y temporales

```bash
tmp="$(mktemp)"
limpiar() {
  rm -f "$tmp"
}
trap limpiar EXIT
echo "trabajo" > "$tmp"
```

`EXIT` se dispara al salir, también si el script aborta. `mktemp -d` crea un directorio único. No uses un nombre fijo en `/tmp`.

## Argumentos con getopts

<figure>
<img src="../diagramas/export/bash-getopts-main.svg" alt="Flujo de getopts hacia la función main">
<figcaption>Figura 2. Las opciones se leen con <code>getopts</code>, se desplazan con <code>shift</code> y el trabajo queda en <code>main</code>. Fuente: <code>diagramas/mermaid/bash/getopts-main.mmd</code>.</figcaption>
</figure>

```bash
verbose=0
salida=""

uso() {
  echo "uso: $0 [-v] [-o archivo] directorio" >&2
}

while getopts ":vo:h" opt; do
  case "$opt" in
    v) verbose=1 ;;
    o) salida="$OPTARG" ;;
    h) uso; exit 0 ;;
    :) echo "falta el valor de -$OPTARG" >&2; uso; exit 2 ;;
    \?) echo "opción no válida: -$OPTARG" >&2; uso; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
```

`getopts` no entiende opciones largas como `--verbose`.

## Subshells y procesos

Un **subshell** es una copia del shell. `( comandos )`, cada tramo de una tubería y `$(comando)` crean uno. Lo que cambia dentro no vuelve al padre.

```bash
total=0
while IFS= read -r linea; do
  total=$((total + 1))
done < lista.txt
```

Un comando terminado en `&` corre en segundo plano. `wait` espera a los hijos. En un script de mantenimiento, no dejes procesos huérfanos.

## Depuración

`bash -n script.sh` comprueba la sintaxis. `bash -x script.sh` imprime cada comando expandido. `set -x` activa la traza y `set +x` la apaga. Los mensajes de diagnóstico van a `stderr`. `shellcheck` señala comillas que faltan y usos dudosos de `"$@"`.

## Tuberías con grep, sed y awk

```bash
grep -E '^error:' registro.txt
sed 's/foo/bar/g' entrada.txt
awk -F: '{ print $1 }' /etc/passwd
awk '{ suma += $1 } END { print suma }' numeros.txt
```

El script que llama sigue siendo responsable de las comillas y del código de salida.

## find, xargs y recorridos seguros

`find` recorre un árbol sin parsear `ls`.

```bash
find laboratorio -type f -name '*.log'
find laboratorio -type f -mtime +7
find laboratorio -type f -size +10M
```

`-print0` y `xargs -0` conservan nombres con espacios:

```bash
find laboratorio -type f -name '*.tmp' -print0 | xargs -0 rm -f
```

En un script de limpieza, `rm` va detrás de un listado, de un dry-run o de una papelera. El recorrido vive dentro del directorio de laboratorio.

## Anatomía de un script de operación

<figure>
<img src="../diagramas/export/bash-ciclo-script.svg" alt="Ciclo de un script robusto">
<figcaption>Figura 3. Ciclo de un script de operación: opciones, validación, trabajo, limpieza y código de salida. Fuente: <code>diagramas/mermaid/bash/ciclo-script.mmd</code>.</figcaption>
</figure>

Un script que puede programarse o repetirse comparte esta forma:

1. Shebang, `set -euo pipefail` y `umask` si escribe archivos.
2. Variables por defecto y función `uso`.
3. `getopts` y validación de rutas.
4. Dry-run cuando la acción modifica o borra.
5. Lock si no debe correr dos veces a la vez.
6. Trabajo, log con fecha y `trap` de limpieza.
7. Código de salida distinto según el fallo.

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 027

dry_run=0
uso() { echo "uso: $0 [-n] directorio" >&2; }
morir() { echo "$*" >&2; exit 1; }

while getopts ":nh" opt; do
  case "$opt" in
    n) dry_run=1 ;;
    h) uso; exit 0 ;;
    *) uso; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 1 ]] || { uso; exit 2; }
[[ -d "$1" ]] || morir "no es un directorio: $1"
```

`-n` como dry-run es una convención reconocible: el script muestra lo que haría y no toca el disco.

## Gestión de archivos

Las operaciones habituales son inventariar, copiar, renombrar, empaquetar y sincronizar. `cp`, `mv` y `mkdir -p` bastan para casos simples. `rsync` conviene cuando hay que repetir la copia: `-a` conserva atributos, `-n` simula, `--delete` borra en destino lo que ya no está en origen. `--delete` solo se usa con dry-run previo y dentro del laboratorio.

```bash
rsync -an origen/ destino/
rsync -a origen/ destino/
tar -czf copia.tar.gz -C laboratorio datos
tar -tzf copia.tar.gz
```

No parsees `ls`. Un glob, `find` o un array de rutas es estable. Para renombrar por lote, calcula el destino en una variable y usa `mv -- "$origen" "$destino"`.

## Limpieza segura

<figure>
<img src="../diagramas/export/bash-limpieza.svg" alt="Flujo de limpieza segura de archivos">
<figcaption>Figura 4. Limpieza segura: listar, filtrar, simular o mover a una papelera, y dejar rastro. Fuente: <code>diagramas/mermaid/bash/limpieza.mmd</code>.</figcaption>
</figure>

Una limpieza de laboratorio sigue este orden: definir el directorio, listar candidatos con `find`, filtrar por tipo y antigüedad, mostrar las acciones si hay dry-run, y solo entonces mover a `laboratorio/.papelera` o borrar. La papelera permite deshacer. El log dice qué se tocó y cuándo.

```bash
papelera="laboratorio/.papelera"
mkdir -p "$papelera"
find laboratorio/tmp -type f -mtime +7 -print0 |
  while IFS= read -r -d '' archivo; do
    echo "mover $archivo"
  done
```

Nunca construyas `rm -rf "$dir"/` sin comprobar que `"$dir"` no está vacío y que apunta al laboratorio.

## Mantenimiento y backups

<figure>
<img src="../diagramas/export/bash-backup.svg" alt="Flujo de backup y rotación">
<figcaption>Figura 5. Un backup de laboratorio comprueba el origen, copia, verifica y rota las copias antiguas. Fuente: <code>diagramas/mermaid/bash/backup.mmd</code>.</figcaption>
</figure>

El mantenimiento repetible es **idempotente**: ejecutarlo dos veces deja el mismo estado. Rotar un log significa renombrar `app.log` a `app.log.1`, comprimir copias viejas y crear un `app.log` vacío. Un backup simple crea un directorio con fecha, copia y escribe un checksum.

```bash
sello="$(date +%Y%m%d-%H%M%S)"
destino="laboratorio/backups/$sello"
mkdir -p "$destino"
tar -czf "$destino/datos.tar.gz" -C laboratorio datos
```

`df -h` informa del espacio. En Linux, `df -i` informa de inodos. Un disco puede llenarse de archivos pequeños aunque queden gigabytes libres.

Para que dos ejecuciones no se pisen, usa un lock. `flock` es habitual en Linux. `mkdir` es atómico y sirve también en macOS:

```bash
lock="laboratorio/run/mantenimiento.lock"
if ! mkdir "$lock" 2>/dev/null; then
  echo "ya hay una ejecución en curso" >&2
  exit 3
fi
trap 'rmdir "$lock"' EXIT
```

<figure>
<img src="../diagramas/export/bash-lock-estados.svg" alt="Estados de un trabajo con lock">
<figcaption>Figura 6. Estados de un trabajo con lock: libre, bloqueado, trabajando o rechazado. Fuente: <code>diagramas/mermaid/bash/lock-estados.mmd</code>.</figcaption>
</figure>

Un envoltorio para cron fija `PATH`, el directorio de trabajo y el log. Cron no carga `.bashrc`.

```bash
#!/usr/bin/env bash
set -euo pipefail
PATH="/usr/bin:/bin:/usr/sbin:/sbin"
cd /ruta/laboratorio
./mantenimiento.sh >> logs/cron.log 2>&1
```

## Instalación idempotente

<figure>
<img src="../diagramas/export/bash-instalacion.svg" alt="Flujo de instalación idempotente">
<figcaption>Figura 7. Instalación idempotente: comprobar, instalar solo lo ausente, desplegar y verificar. Fuente: <code>diagramas/mermaid/bash/instalacion.mmd</code>.</figcaption>
</figure>

Un instalador de laboratorio no asume que la máquina está vacía. Comprueba `command -v`, detecta `apt-get` o `dnf`, instala solo lo que falta y verifica la versión al final. En el laboratorio didáctico, si no hay privilegios, el script se detiene con un mensaje claro o instala en `$HOME`.

```bash
necesita() {
  command -v "$1" >/dev/null 2>&1
}

if ! necesita rsync; then
  echo "falta rsync" >&2
  exit 1
fi
```

Desplegar un script en `~/bin` es copiar, dar permiso de ejecución y comprobar que `command -v` lo encuentra si `~/bin` está en el `PATH`. Una plantilla de configuración se escribe solo si el archivo de destino no existe, para no pisar cambios locales.

## Seguridad local

<figure>
<img src="../diagramas/export/bash-permisos.svg" alt="Auditoría de permisos de archivos">
<figcaption>Figura 8. Auditoría local de permisos: tipo, bits y escritura para todos. Fuente: <code>diagramas/mermaid/bash/permisos.mmd</code>.</figcaption>
</figure>

Un script de operación endurece su entorno:

- `umask 027` para que los archivos nuevos no nazcan escribibles por todos.
- `PATH` explícito, para no ejecutar un binario plantado en el directorio actual.
- Secretos en un archivo de entorno con modo `600`, nunca en el propio script.
- Comprobación de checksums con `sha256sum` o `shasum -a 256`.

```bash
umask 027
PATH="/usr/bin:/bin:/usr/sbin:/sbin:${HOME}/bin"
```

La auditoría de laboratorio lista archivos world-writable, scripts que contienen patrones de secreto (`PASSWORD=`, `API_KEY=`) y claves públicas de un `authorized_keys` de prueba. Es lectura e informe. No modifica cuentas reales ni prueba accesos ajenos.

`stat` cambia entre Linux y macOS. En Linux, `stat -c '%a %n' archivo`. En macOS, `stat -f '%OLp %N' archivo`. Un script portable detecta el sistema o usa `find -perm`.

## Monitoreo

<figure>
<img src="../diagramas/export/bash-monitoreo.svg" alt="Ciclo de monitoreo por umbral">
<figcaption>Figura 9. Ciclo de monitoreo: muestra, umbral, log o alerta, y espera. Fuente: <code>diagramas/mermaid/bash/monitoreo.mmd</code>.</figcaption>
</figure>

Un monitor de laboratorio toma una muestra, la compara con un umbral y escribe un log. No hace falta un agente externo para aprender el patrón.

```bash
df -h laboratorio
ps -p "$pid" >/dev/null 2>&1
```

En Linux, `/proc/loadavg` y `free -m` dan carga y memoria. En macOS, `sysctl -n vm.loadavg` y `vm_stat` cubren un snapshot didáctico. El script debe detectar qué herramienta hay y fallar con un mensaje si no puede medir.

La alerta más simple es una línea en el log cuando el uso de disco supera un porcentaje. El panel de salud reúne disco, proceso y última copia de backup en un solo informe.

## Laboratorio de las prácticas

Todas las prácticas usan un directorio de trabajo. Créalo una vez:

```bash
export LAB="$HOME/lab-bash"
mkdir -p "$LAB"/{datos,tmp,logs,backups,papelera,bin,run}
cd "$LAB"
```

Las soluciones asumen Bash 4+, `set -euo pipefail` y rutas entre comillas. Si un comando no existe en tu sistema, la práctica lo dice. Ejecuta primero con dry-run cuando la solución lo ofrezca.

<figure>
<img src="../diagramas/export/bash-mapa-practicas.svg" alt="Mapa de las cincuenta prácticas">
<figcaption>Figura 10. Mapa de las cincuenta prácticas: fundamentos y control, operación de archivos, mantenimiento e instalación, seguridad local y monitoreo. Fuente: <code>diagramas/mermaid/bash/mapa-practicas.mmd</code>.</figcaption>
</figure>

| N. | Práctica | Bloque |
| --- | --- | --- |
| 01 | Primer script y códigos de salida | Fundamentos |
| 02 | Comillas y nombres con espacios | Fundamentos |
| 03 | Redirección y log | Fundamentos |
| 04 | Tuberías y pipefail | Fundamentos |
| 05 | Globbing seguro | Fundamentos |
| 06 | Lectura línea a línea | Fundamentos |
| 07 | Argumentos posicionales | Fundamentos |
| 08 | Menú con case | Fundamentos |
| 09 | Validar entradas | Control |
| 10 | Recorrer con find | Control |
| 11 | Reintentos con until | Control |
| 12 | Funciones y local | Control |
| 13 | Arrays de archivos | Control |
| 14 | Opciones con getopts | Control |
| 15 | Temporales y trap | Control |
| 16 | Depurar con bash -x | Control |
| 17 | Inventario de un árbol | Archivos |
| 18 | Copia con rsync y dry-run | Archivos |
| 19 | Renombrado por lote | Archivos |
| 20 | Duplicados por checksum | Archivos |
| 21 | Organizar por extensión | Archivos |
| 22 | Empaquetar y verificar tar | Archivos |
| 23 | Sincronizar dos carpetas | Archivos |
| 24 | Archivos grandes | Archivos |
| 25 | Limpieza por antigüedad | Archivos |
| 26 | Papelera local | Archivos |
| 27 | Rotación de logs | Mantenimiento |
| 28 | Espacio en disco | Mantenimiento |
| 29 | Informe de inodos | Mantenimiento |
| 30 | Tarea diaria idempotente | Mantenimiento |
| 31 | Lock con mkdir | Mantenimiento |
| 32 | Envoltorio para cron | Mantenimiento |
| 33 | Backup simple | Mantenimiento |
| 34 | Salud del directorio | Mantenimiento |
| 35 | Comprobar dependencias | Instalación |
| 36 | Instalar lo ausente | Instalación |
| 37 | Desplegar en bin | Instalación |
| 38 | Plantilla de configuración | Instalación |
| 39 | Verificar versión | Instalación |
| 40 | Desinstalar con rastro | Instalación |
| 41 | Archivos world-writable | Seguridad |
| 42 | Secretos en scripts | Seguridad |
| 43 | Endurecer PATH y umask | Seguridad |
| 44 | Integridad SHA-256 | Seguridad |
| 45 | Usuarios y shells | Seguridad |
| 46 | authorized_keys de laboratorio | Seguridad |
| 47 | Snapshot de recursos | Monitoreo |
| 48 | Vigilar un proceso | Monitoreo |
| 49 | Alerta por umbral | Monitoreo |
| 50 | Panel de salud | Monitoreo |

## Prácticas 01 a 08. Fundamentos

### Práctica 01. Primer script y códigos de salida

**Objetivo.** Crear un script ejecutable que distinga éxito y fallo.

**Conceptos.** Shebang, `chmod`, `exit`, `$?`.

**Preparación.** `mkdir -p "$LAB/bin"` y trabaja en `$LAB`.

**Tareas.** Escribe `bin/hola.sh` que imprima la fecha. Si recibe el argumento `fallar`, termina con código 1. En otro caso, termina con 0.

**Criterio de éxito.** `./bin/hola.sh` sale con 0. `./bin/hola.sh fallar` sale con 1.

**Pistas.** Comprueba `$#` y usa `exit`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "fecha=$(date +%F)"
if [[ "${1:-}" == "fallar" ]]; then
  echo "fallo pedido" >&2
  exit 1
fi
exit 0
```

### Práctica 02. Comillas y nombres con espacios

**Objetivo.** Recorrer archivos cuyo nombre contiene espacios.

**Conceptos.** Comillas dobles, globbing.

**Preparación.** `mkdir -p "$LAB/datos"` y crea `"$LAB/datos/informe final.txt"`.

**Tareas.** Escribe un script que liste cada `.txt` de `datos` en una línea, sin partir el nombre.

**Criterio de éxito.** Aparece `informe final.txt` en una sola línea.

**Pistas.** `for archivo in datos/*.txt` y `"$archivo"`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
for archivo in datos/*.txt; do
  printf '%s\n' "$archivo"
done
```

### Práctica 03. Redirección y log

**Objetivo.** Separar resultado y diagnóstico.

**Conceptos.** `>`, `>>`, `stderr`.

**Preparación.** `mkdir -p "$LAB/logs"`.

**Tareas.** El script escribe `ok` en `logs/salida.txt` y, si falta el directorio `datos`, escribe el error en `logs/error.txt`.

**Criterio de éxito.** `salida.txt` contiene `ok`. Si renombras `datos`, `error.txt` recoge el fallo y el código es 1.

**Pistas.** `echo mensaje >&2`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p logs
if [[ ! -d datos ]]; then
  echo "falta datos" >> logs/error.txt
  exit 1
fi
echo "ok" > logs/salida.txt
```

### Práctica 04. Tuberías y pipefail

**Objetivo.** Detectar un fallo en medio de una tubería.

**Conceptos.** `|`, `pipefail`, `PIPESTATUS`.

**Preparación.** Ninguna extra.

**Tareas.** Ejecuta `false | true` con y sin `pipefail`. Imprime el código de salida de cada caso.

**Criterio de éxito.** Sin `pipefail` el código es 0. Con `pipefail` es distinto de 0.

**Pistas.** `set -o pipefail`.

**Solución.**

```bash
#!/usr/bin/env bash
set +o pipefail
false | true
echo "sin pipefail=$?"
set -o pipefail
false | true
echo "con pipefail=$?"
```

### Práctica 05. Globbing seguro

**Objetivo.** No tratar un patrón vacío como si fuera un archivo.

**Conceptos.** `nullglob`, `[[ -e ]]`.

**Preparación.** Asegúrate de que no hay `*.xyz` en `$LAB`.

**Tareas.** Recorre `*.xyz` y, si no hay coincidencias, imprime `sin archivos`.

**Criterio de éxito.** No aparece el texto literal `*.xyz` como nombre de archivo.

**Pistas.** `shopt -s nullglob`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
archivos=(*.xyz)
if [[ ${#archivos[@]} -eq 0 ]]; then
  echo "sin archivos"
  exit 0
fi
printf '%s\n' "${archivos[@]}"
```

### Práctica 06. Lectura línea a línea

**Objetivo.** Leer un archivo conservando espacios.

**Conceptos.** `while IFS= read -r`.

**Preparación.** Crea `datos/lista.txt` con tres líneas, una de ellas con espacios al inicio.

**Tareas.** Numera cada línea al imprimirla.

**Criterio de éxito.** La línea con espacios conserva esos espacios.

**Pistas.** No uses `for x in $(cat archivo)`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
n=0
while IFS= read -r linea; do
  n=$((n + 1))
  printf '%d:%s\n' "$n" "$linea"
done < datos/lista.txt
```

### Práctica 07. Argumentos posicionales

**Objetivo.** Exigir un directorio y rechazar el uso incorrecto.

**Conceptos.** `$#`, `$1`, código 2.

**Preparación.** Ninguna extra.

**Tareas.** Si no hay exactamente un argumento, muestra el uso. Si el argumento no es un directorio, falla.

**Criterio de éxito.** Sin argumentos sale con 2. Con `datos` imprime la ruta absoluta.

**Pistas.** `cd "$1" && pwd`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 1 ]]; then
  echo "uso: $0 directorio" >&2
  exit 2
fi
if [[ ! -d "$1" ]]; then
  echo "no es un directorio: $1" >&2
  exit 1
fi
( cd "$1" && pwd )
```

### Práctica 08. Menú con case

**Objetivo.** Despachar una acción por nombre.

**Conceptos.** `case`, `*)`.

**Preparación.** Ninguna extra.

**Tareas.** Acepta `estado`, `fecha` o `ayuda`. Cualquier otro valor muestra el uso y sale con 2.

**Criterio de éxito.** `fecha` imprime `date +%F`. Un verbo desconocido no ejecuta nada más.

**Pistas.** `accion="${1:-}"`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
accion="${1:-}"
case "$accion" in
  estado) echo "laboratorio=$PWD" ;;
  fecha) date +%F ;;
  ayuda) echo "uso: $0 estado|fecha|ayuda" ;;
  *)
    echo "uso: $0 estado|fecha|ayuda" >&2
    exit 2
    ;;
esac
```

## Prácticas 09 a 16. Control y funciones

### Práctica 09. Validar entradas

**Objetivo.** Rechazar un número de días que no sea entero positivo.

**Conceptos.** `[[ ]]`, patrones, `exit 2`.

**Preparación.** Ninguna extra.

**Tareas.** Recibe un entero `dias`. Si no es un número mayor que 0, falla.

**Criterio de éxito.** `7` imprime `dias=7`. `0`, `-1` y `abc` fallan.

**Pistas.** `[[ "$1" =~ ^[1-9][0-9]*$ ]]`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
dias="${1:-}"
if [[ ! "$dias" =~ ^[1-9][0-9]*$ ]]; then
  echo "uso: $0 dias" >&2
  exit 2
fi
echo "dias=$dias"
```

### Práctica 10. Recorrer con find

**Objetivo.** Contar archivos `.log` bajo `datos`, incluidos subdirectorios.

**Conceptos.** `find`, `print0`, subshell.

**Preparación.** Crea `datos/a.log`, `datos/sub/b.log` y `datos/nota.txt`.

**Tareas.** Imprime el total. Los nombres pueden tener espacios.

**Criterio de éxito.** El total es 2.

**Pistas.** No uses `for f in $(find ...)`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
total=0
while IFS= read -r -d '' archivo; do
  total=$((total + 1))
done < <(find datos -type f -name '*.log' -print0)
echo "logs=$total"
```

### Práctica 11. Reintentos con until

**Objetivo.** Esperar a que exista un archivo, con tope de intentos.

**Conceptos.** `until`, `sleep`, contador.

**Preparación.** Borra `tmp/listo` si existe.

**Tareas.** Espera hasta 5 segundos a que aparezca `tmp/listo`. En otra terminal puedes crearlo.

**Criterio de éxito.** Si el archivo aparece, sale con 0. Si no, sale con 1.

**Pistas.** Un `for` de intentos también vale.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
intentos=0
until [[ -f tmp/listo ]]; do
  intentos=$((intentos + 1))
  if [[ "$intentos" -ge 5 ]]; then
    echo "tiempo agotado" >&2
    exit 1
  fi
  sleep 1
done
echo "listo"
```

### Práctica 12. Funciones y local

**Objetivo.** Encapsular un cálculo sin pisar variables globales.

**Conceptos.** `local`, `return`, captura de salida.

**Preparación.** Crea algunos archivos en `datos`.

**Tareas.** Una función `contar` imprime el número de archivos regulares de un directorio. El script imprime `total=N`.

**Criterio de éxito.** Una variable global `total` previa no cambia dentro de la función.

**Pistas.** `local total`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
contar() {
  local dir="$1"
  local total=0
  local archivo
  while IFS= read -r -d '' archivo; do
    total=$((total + 1))
  done < <(find "$dir" -type f -print0)
  echo "$total"
}
echo "total=$(contar datos)"
```

### Práctica 13. Arrays de archivos

**Objetivo.** Guardar rutas en un array y procesarlas.

**Conceptos.** Arrays indexados, `"${array[@]}"`.

**Preparación.** Varios `.txt` en `datos`.

**Tareas.** Carga los `.txt` en un array, imprime cuántos hay y el primero.

**Criterio de éxito.** Un nombre con espacios ocupa un solo elemento.

**Pistas.** `mapfile` es de Bash 4; un bucle también vale.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
archivos=(datos/*.txt)
echo "n=${#archivos[@]}"
if [[ ${#archivos[@]} -gt 0 ]]; then
  echo "primero=${archivos[0]}"
fi
```

### Práctica 14. Opciones con getopts

**Objetivo.** Aceptar `-v` y `-o archivo`.

**Conceptos.** `getopts`, `OPTARG`, `shift`.

**Preparación.** Ninguna extra.

**Tareas.** `-v` activa detalle. `-o` indica el archivo de salida. El argumento posicional es un directorio.

**Criterio de éxito.** `-x` sale con 2. `-o informe.txt datos` escribe el nombre del directorio en ese archivo.

**Pistas.** Cadena `:vo:h`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
verbose=0
salida=""
uso() { echo "uso: $0 [-v] [-o archivo] directorio" >&2; }
while getopts ":vo:h" opt; do
  case "$opt" in
    v) verbose=1 ;;
    o) salida="$OPTARG" ;;
    h) uso; exit 0 ;;
    *) uso; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 1 && -d "$1" ]] || { uso; exit 2; }
linea="dir=$1"
[[ "$verbose" -eq 1 ]] && echo "$linea" >&2
if [[ -n "$salida" ]]; then
  printf '%s\n' "$linea" > "$salida"
else
  printf '%s\n' "$linea"
fi
```

### Práctica 15. Temporales y trap

**Objetivo.** Crear un temporal y borrarlo aunque el script falle.

**Conceptos.** `mktemp`, `trap EXIT`.

**Preparación.** Ninguna extra.

**Tareas.** Crea un temporal, escribe la fecha y, si recibe `fallar`, sale con 1. Al terminar no debe quedar el temporal.

**Criterio de éxito.** Tras el fallo, el archivo temporal ya no existe.

**Pistas.** Guarda la ruta en una variable global para el `trap`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
date +%F > "$tmp"
cat "$tmp"
if [[ "${1:-}" == "fallar" ]]; then
  exit 1
fi
```

### Práctica 16. Depurar con bash -x

**Objetivo.** Ver la expansión de un script defectuoso.

**Conceptos.** `bash -x`, `stderr`.

**Preparación.** Copia la solución de la práctica 02 a `bin/lista.sh`.

**Tareas.** Ejecuta `bash -x bin/lista.sh` y guarda la traza en `logs/traza.txt`.

**Criterio de éxito.** La traza muestra las líneas con `+` y los nombres expandidos.

**Pistas.** `bash -x script.sh 2> logs/traza.txt`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p logs
bash -x bin/lista.sh 2> logs/traza.txt
grep -q '^+ ' logs/traza.txt
echo "traza guardada"
```

## Prácticas 17 a 26. Gestión de archivos

### Práctica 17. Inventario de un árbol

**Objetivo.** Generar un inventario CSV de archivos regulares.

**Conceptos.** `find`, tamaño, ruta.

**Preparación.** Árbol `datos` con varios archivos.

**Tareas.** Escribe `logs/inventario.csv` con cabecera `ruta,bytes`.

**Criterio de éxito.** Cada archivo regular aparece una vez. Un nombre con coma o espacio no rompe el CSV: usa comillas.

**Pistas.** `wc -c < "$archivo"` es portable para el tamaño.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p logs
out="logs/inventario.csv"
echo "ruta,bytes" > "$out"
while IFS= read -r -d '' archivo; do
  bytes="$(wc -c < "$archivo" | tr -d ' ')"
  printf '"%s",%s\n' "$archivo" "$bytes" >> "$out"
done < <(find datos -type f -print0)
```

### Práctica 18. Copia con rsync y dry-run

**Objetivo.** Simular y después copiar `datos` a `backups/datos`.

**Conceptos.** `rsync -a`, `-n`.

**Preparación.** `command -v rsync`.

**Tareas.** Si el primer argumento es `-n`, solo simula. Si no, copia.

**Criterio de éxito.** Con `-n` no aparece `backups/datos`. Sin `-n`, el destino existe.

**Pistas.** `rsync -an datos/ backups/datos/`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
command -v rsync >/dev/null || { echo "falta rsync" >&2; exit 1; }
mkdir -p backups
opts=(-a)
[[ "${1:-}" == "-n" ]] && opts+=(-n)
rsync "${opts[@]}" datos/ backups/datos/
```

### Práctica 19. Renombrado por lote

**Objetivo.** Añadir el prefijo `lab-` a los `.txt` de `datos`.

**Conceptos.** `mv`, dry-run.

**Preparación.** Archivos `.txt` en `datos`, sin subdirectorios para esta práctica.

**Tareas.** Con `-n` muestra `origen -> destino`. Sin `-n` renombra. No pises un destino existente.

**Criterio de éxito.** Tras la ejecución real, `datos/lab-*.txt` existe y no queda el nombre antiguo.

**Pistas.** `base="$(basename "$archivo")"`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
dry=0
[[ "${1:-}" == "-n" ]] && dry=1
shopt -s nullglob
for archivo in datos/*.txt; do
  base="$(basename "$archivo")"
  [[ "$base" == lab-* ]] && continue
  destino="datos/lab-$base"
  if [[ -e "$destino" ]]; then
    echo "ya existe $destino" >&2
    exit 1
  fi
  if [[ "$dry" -eq 1 ]]; then
    echo "$archivo -> $destino"
  else
    mv -- "$archivo" "$destino"
  fi
done
```

### Práctica 20. Duplicados por checksum

**Objetivo.** Encontrar archivos con el mismo contenido.

**Conceptos.** SHA-256, `sort`, agrupación.

**Preparación.** Copia el mismo texto a `datos/uno.txt` y `datos/copia.txt`.

**Tareas.** Imprime los grupos de rutas que comparten checksum.

**Criterio de éxito.** `uno.txt` y `copia.txt` aparecen juntos.

**Pistas.** En macOS puede usarse `shasum -a 256`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
suma() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1" | awk '{ print $1 }'
  else
    shasum -a 256 "$1" | awk '{ print $1 }'
  fi
}
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
while IFS= read -r -d '' archivo; do
  printf '%s\t%s\n' "$(suma "$archivo")" "$archivo"
done < <(find datos -type f -print0) | sort > "$tmp"
awk -F '\t' '
  { cuenta[$1]++; lineas[$1] = lineas[$1] $2 "\n" }
  END {
    for (hash in cuenta) {
      if (cuenta[hash] > 1) {
        print "hash=" hash
        printf "%s", lineas[hash]
      }
    }
  }
' "$tmp"
```

### Práctica 21. Organizar por extensión

**Objetivo.** Mover cada archivo de `tmp/entrada` a `tmp/por-tipo/EXT`.

**Conceptos.** `${nombre##*.}`, `mkdir -p`, `mv`.

**Preparación.** Crea `tmp/entrada` con `a.txt`, `b.log` y `README`.

**Tareas.** Los archivos sin extensión van a `tmp/por-tipo/sin-extension`. Dry-run con `-n`.

**Criterio de éxito.** `a.txt` queda en `tmp/por-tipo/txt`.

**Pistas.** No organices directorios, solo archivos regulares.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
dry=0
[[ "${1:-}" == "-n" ]] && dry=1
origen="tmp/entrada"
while IFS= read -r -d '' archivo; do
  base="$(basename "$archivo")"
  if [[ "$base" == *.* && "$base" != .* ]]; then
    ext="${base##*.}"
  else
    ext="sin-extension"
  fi
  destino="tmp/por-tipo/$ext"
  if [[ "$dry" -eq 1 ]]; then
    echo "$archivo -> $destino/$base"
  else
    mkdir -p "$destino"
    mv -- "$archivo" "$destino/$base"
  fi
done < <(find "$origen" -type f -print0)
```

### Práctica 22. Empaquetar y verificar tar

**Objetivo.** Crear un `tar.gz` y comprobar que se puede listar.

**Conceptos.** `tar -czf`, `tar -tzf`.

**Preparación.** Directorio `datos`.

**Tareas.** Genera `backups/datos.tar.gz` y verifica que `datos` aparece en el listado.

**Criterio de éxito.** `tar -tzf` termina con 0 y el archivo no está vacío.

**Pistas.** `-C` evita guardar rutas absolutas.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p backups
tar -czf backups/datos.tar.gz -C . datos
[[ -s backups/datos.tar.gz ]]
tar -tzf backups/datos.tar.gz >/dev/null
echo "paquete verificado"
```

### Práctica 23. Sincronizar dos carpetas

**Objetivo.** Dejar `tmp/espejo` igual que `datos`.

**Conceptos.** `rsync -a --delete`, dry-run obligatorio previo.

**Preparación.** Copia inicial y un archivo extra en el espejo.

**Tareas.** El script exige `-n` o `--aplicar`. Con `--delete` solo en `--aplicar`.

**Criterio de éxito.** Tras `--aplicar`, el archivo extra del espejo desaparece.

**Pistas.** Nunca uses `--delete` sin haber mirado el dry-run.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
modo="${1:-}"
mkdir -p tmp/espejo
case "$modo" in
  -n) rsync -an --delete datos/ tmp/espejo/ ;;
  --aplicar) rsync -a --delete datos/ tmp/espejo/ ;;
  *)
    echo "uso: $0 -n|--aplicar" >&2
    exit 2
    ;;
esac
```

### Práctica 24. Archivos grandes

**Objetivo.** Listar los archivos de `datos` que superan un tamaño.

**Conceptos.** `find -size`, orden.

**Preparación.** Crea un archivo de más de 100 KiB: `dd if=/dev/zero of=datos/grande.bin bs=1024 count=120`.

**Tareas.** Recibe el tamaño mínimo en KiB e imprime ruta y bytes.

**Criterio de éxito.** `grande.bin` aparece cuando el umbral es 100.

**Pistas.** `find datos -type f -size +100k`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
kib="${1:-}"
[[ "$kib" =~ ^[1-9][0-9]*$ ]] || { echo "uso: $0 kib" >&2; exit 2; }
while IFS= read -r -d '' archivo; do
  bytes="$(wc -c < "$archivo" | tr -d ' ')"
  printf '%s %s\n' "$bytes" "$archivo"
done < <(find datos -type f -size +"${kib}"k -print0)
```

### Práctica 25. Limpieza por antigüedad

**Objetivo.** Localizar `.tmp` de más de N días en `tmp`.

**Conceptos.** `find -mtime`, dry-run.

**Preparación.** Crea `tmp/viejo.tmp` y fuerza su fecha: `touch -t 202001010000 tmp/viejo.tmp`.

**Tareas.** Con `-n` lista. Sin `-n` mueve a `papelera`.

**Criterio de éxito.** Tras la ejecución real, `viejo.tmp` ya no está en `tmp` y sí en `papelera`.

**Pistas.** `-mtime +0` no es lo mismo que un día completo; para el laboratorio, `-mtime +7` con fecha forzada basta.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
dry=0
[[ "${1:-}" == "-n" ]] && dry=1
mkdir -p papelera
while IFS= read -r -d '' archivo; do
  if [[ "$dry" -eq 1 ]]; then
    echo "candidato $archivo"
  else
    mv -- "$archivo" "papelera/$(basename "$archivo")"
  fi
done < <(find tmp -type f -name '*.tmp' -mtime +7 -print0)
```

### Práctica 26. Papelera local

**Objetivo.** Borrar pasando siempre por `papelera`, con restauración.

**Conceptos.** `mv`, `case`.

**Preparación.** Un archivo `datos/borrar.txt`.

**Tareas.** `tirar archivo` mueve a `papelera`. `restaurar nombre` lo devuelve a `datos`. `vaciar` exige `--si`.

**Criterio de éxito.** Tras `tirar` y `restaurar`, el archivo vuelve a `datos`. `vaciar` sin `--si` no borra.

**Pistas.** No uses `rm` en `tirar`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p papelera datos
accion="${1:-}"
case "$accion" in
  tirar)
    [[ -f "${2:-}" ]] || { echo "falta archivo" >&2; exit 2; }
    mv -- "$2" "papelera/$(basename "$2")"
    ;;
  restaurar)
    [[ -f "papelera/${2:-}" ]] || { echo "no está en papelera" >&2; exit 1; }
    mv -- "papelera/$2" "datos/$2"
    ;;
  vaciar)
    [[ "${2:-}" == "--si" ]] || { echo "uso: $0 vaciar --si" >&2; exit 2; }
    find papelera -type f -delete
    ;;
  *)
    echo "uso: $0 tirar|restaurar|vaciar" >&2
    exit 2
    ;;
esac
```

## Prácticas 27 a 34. Mantenimiento

### Práctica 27. Rotación de logs

**Objetivo.** Rotar `logs/app.log` conservando tres copias.

**Conceptos.** `mv`, `gzip`, idempotencia.

**Preparación.** `echo linea >> logs/app.log`.

**Tareas.** `app.log.2.gz` pasa a `.3.gz` si existe, `.1` se comprime a `.2.gz`, el actual pasa a `.1` y se crea un `app.log` vacío.

**Criterio de éxito.** Tras rotar, `app.log` existe y está vacío. El contenido anterior está en `app.log.1`.

**Pistas.** Borra `.3.gz` antes de desplazar.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
log="logs/app.log"
mkdir -p logs
[[ -f "$log" ]] || : > "$log"
rm -f "$log.3.gz"
[[ -f "$log.2.gz" ]] && mv -- "$log.2.gz" "$log.3.gz"
if [[ -f "$log.1" ]]; then
  gzip -f "$log.1"
  mv -- "$log.1.gz" "$log.2.gz"
fi
mv -- "$log" "$log.1"
: > "$log"
```

### Práctica 28. Espacio en disco

**Objetivo.** Informar del uso del sistema de archivos del laboratorio.

**Conceptos.** `df -h`, `awk`.

**Preparación.** Ninguna extra.

**Tareas.** Imprime el porcentaje de uso de `$LAB`. Si supera un umbral pasado como argumento, sale con 1.

**Criterio de éxito.** Con umbral 100, casi siempre sale con 0. Con umbral 1, suele salir con 1.

**Pistas.** En `df`, el porcentaje suele ser la quinta columna; comprueba con `df -P`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
umbral="${1:-90}"
uso="$(df -P "$PWD" | awk 'NR==2 { gsub("%","",$5); print $5 }')"
echo "uso=${uso}%"
if [[ "$uso" -ge "$umbral" ]]; then
  echo "umbral superado" >&2
  exit 1
fi
```

### Práctica 29. Informe de inodos

**Objetivo.** Distinguir disco lleno de inodos agotados.

**Conceptos.** `df -i` en Linux, alternativa en macOS.

**Preparación.** Ninguna extra.

**Tareas.** Si `df -i` funciona, imprime el porcentaje de inodos. Si no, informa de que el sistema no ofrece esa métrica y sale con 0.

**Criterio de éxito.** El script no aborta en macOS.

**Pistas.** `df -i "$PWD" >/dev/null 2>&1`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
if df -i "$PWD" >/dev/null 2>&1; then
  df -i "$PWD"
else
  echo "este sistema no informa de inodos con df -i"
fi
```

### Práctica 30. Tarea diaria idempotente

**Objetivo.** Crear la estructura del laboratorio si falta, sin romper lo que ya existe.

**Conceptos.** `mkdir -p`, `: >` solo si no existe.

**Preparación.** Borra `run` y vuelve a ejecutar dos veces.

**Tareas.** Asegura `datos`, `tmp`, `logs`, `backups`, `papelera`, `bin` y `run`. Crea `logs/app.log` solo si no existe.

**Criterio de éxito.** La segunda ejecución no vacía `logs/app.log`.

**Pistas.** `[[ -f logs/app.log ]] || : > logs/app.log`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p datos tmp logs backups papelera bin run
[[ -f logs/app.log ]] || : > logs/app.log
echo "estructura lista"
```

### Práctica 31. Lock con mkdir

**Objetivo.** Impedir dos ejecuciones simultáneas.

**Conceptos.** `mkdir` atómico, `trap`, código 3.

**Preparación.** `mkdir -p run`.

**Tareas.** El script toma `run/trabajo.lock`, duerme 5 segundos y libera. Una segunda instancia debe fallar.

**Criterio de éxito.** La segunda instancia sale con 3 mientras la primera duerme. Al terminar, el directorio lock no existe.

**Pistas.** `trap 'rmdir "$lock"' EXIT`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p run
lock="run/trabajo.lock"
if ! mkdir "$lock" 2>/dev/null; then
  echo "ocupado" >&2
  exit 3
fi
trap 'rmdir "$lock"' EXIT
echo "trabajando"
sleep 5
```

### Práctica 32. Envoltorio para cron

**Objetivo.** Lanzar otra práctica con `PATH` y log fijos.

**Conceptos.** Entorno mínimo, redirección.

**Preparación.** La práctica 30 guardada como `bin/estructura.sh`.

**Tareas.** El envoltorio hace `cd` al laboratorio, ejecuta `bin/estructura.sh` y añade la salida a `logs/cron.log`.

**Criterio de éxito.** Tras ejecutarlo, `logs/cron.log` contiene `estructura lista`.

**Pistas.** Cron no hereda tu `PATH` interactivo.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
PATH="/usr/bin:/bin:/usr/sbin:/sbin:${HOME}/bin"
raiz="$(cd "$(dirname "$0")/.." && pwd)"
cd "$raiz"
mkdir -p logs
{
  echo "$(date +'%F %T') inicio"
  bash bin/estructura.sh
  echo "$(date +'%F %T') fin"
} >> logs/cron.log 2>&1
```

### Práctica 33. Backup simple

**Objetivo.** Guardar `datos` en un directorio con fecha y un checksum.

**Conceptos.** `tar`, `date`, SHA-256.

**Preparación.** Contenido en `datos`.

**Tareas.** Crea `backups/AAAAmmdd-HHMMSS/datos.tar.gz` y `SHA256`.

**Criterio de éxito.** El checksum verifica el paquete.

**Pistas.** `shasum -a 256` o `sha256sum`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
sello="$(date +%Y%m%d-%H%M%S)"
destino="backups/$sello"
mkdir -p "$destino"
tar -czf "$destino/datos.tar.gz" -C . datos
if command -v sha256sum >/dev/null; then
  sha256sum "$destino/datos.tar.gz" > "$destino/SHA256"
else
  shasum -a 256 "$destino/datos.tar.gz" > "$destino/SHA256"
fi
echo "$destino"
```

### Práctica 34. Salud del directorio

**Objetivo.** Un informe corto: archivos, bytes y última copia.

**Conceptos.** `find`, `du`, comodines.

**Preparación.** Un backup de la práctica 33.

**Tareas.** Imprime número de archivos en `datos`, tamaño de `datos` y el backup más reciente.

**Criterio de éxito.** El informe cabe en tres líneas y no falla si aún no hay backups.

**Pistas.** `du -sk datos`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
n="$(find datos -type f | wc -l | tr -d ' ')"
kb="$(du -sk datos | awk '{ print $1 }')"
ultimo="ninguno"
shopt -s nullglob
copias=(backups/20*)
if [[ ${#copias[@]} -gt 0 ]]; then
  ultimo="${copias[${#copias[@]}-1]}"
fi
echo "archivos=$n"
echo "kib=$kb"
echo "ultimo_backup=$ultimo"
```

## Prácticas 35 a 40. Instalación

### Práctica 35. Comprobar dependencias

**Objetivo.** Verificar que existen `bash`, `tar` y `rsync`.

**Conceptos.** `command -v`.

**Preparación.** Ninguna extra.

**Tareas.** Recorre una lista de comandos. Si falta alguno, imprímelo y sale con 1.

**Criterio de éxito.** Con las tres herramientas presentes, imprime `dependencias ok`.

**Pistas.** No uses `which`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
faltan=0
for cmd in bash tar rsync; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "falta $cmd" >&2
    faltan=1
  fi
done
[[ "$faltan" -eq 0 ]] || exit 1
echo "dependencias ok"
```

### Práctica 36. Instalar lo ausente

**Objetivo.** Detectar el gestor de paquetes y no reinstalar lo presente.

**Conceptos.** `apt-get`, `dnf`, dry-run.

**Preparación.** Laboratorio Linux con privilegios, o modo simulación.

**Tareas.** Si `rsync` existe, no instala. Si falta, muestra el comando. Solo instala con `--aplicar` y privilegios.

**Criterio de éxito.** Con `rsync` presente, imprime `ya instalado`. Sin `--aplicar`, no llama al gestor.

**Pistas.** En el laboratorio didáctico, simular es el camino por defecto.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
aplicar=0
[[ "${1:-}" == "--aplicar" ]] && aplicar=1
if command -v rsync >/dev/null 2>&1; then
  echo "ya instalado"
  exit 0
fi
if command -v apt-get >/dev/null 2>&1; then
  cmd=(sudo apt-get install -y rsync)
elif command -v dnf >/dev/null 2>&1; then
  cmd=(sudo dnf install -y rsync)
else
  echo "no hay apt-get ni dnf" >&2
  exit 1
fi
echo "simulado: ${cmd[*]}"
if [[ "$aplicar" -eq 1 ]]; then
  "${cmd[@]}"
fi
```

### Práctica 37. Desplegar en bin

**Objetivo.** Instalar un script en `$LAB/bin` y dejarlo ejecutable.

**Conceptos.** `install` o `cp` + `chmod`.

**Preparación.** Un script `hola.sh` en el directorio actual.

**Tareas.** Copia a `bin/hola.sh` con modo `755`. Si ya existe y es igual, no hace nada.

**Criterio de éxito.** `bin/hola.sh` es ejecutable. La segunda ejecución imprime `sin cambios`.

**Pistas.** `cmp -s origen destino`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
origen="${1:-hola.sh}"
destino="bin/hola.sh"
mkdir -p bin
[[ -f "$origen" ]] || { echo "falta $origen" >&2; exit 1; }
if [[ -f "$destino" ]] && cmp -s "$origen" "$destino"; then
  echo "sin cambios"
  exit 0
fi
cp -- "$origen" "$destino"
chmod 755 "$destino"
echo "desplegado $destino"
```

### Práctica 38. Plantilla de configuración

**Objetivo.** Crear `datos/app.conf` solo si no existe.

**Conceptos.** Here-doc, no pisar configuración local.

**Preparación.** Borra `datos/app.conf` si existe.

**Tareas.** Escribe `entorno=laboratorio` y `log=logs/app.log`. Si el archivo ya existe, respétalo.

**Criterio de éxito.** Tras editar el archivo a mano, una segunda ejecución no lo pisa.

**Pistas.** `[[ -f datos/app.conf ]]`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
conf="datos/app.conf"
if [[ -f "$conf" ]]; then
  echo "se conserva $conf"
  exit 0
fi
cat > "$conf" <<'EOF'
entorno=laboratorio
log=logs/app.log
EOF
echo "creado $conf"
```

### Práctica 39. Verificar versión

**Objetivo.** Comprobar que `bash` es 4 o posterior.

**Conceptos.** `BASH_VERSINFO`.

**Preparación.** Ninguna extra.

**Tareas.** Imprime la versión. Si es menor que 4, sale con 1.

**Criterio de éxito.** En Bash 3.2 el script falla. En Bash 4+ imprime `version ok`.

**Pistas.** `${BASH_VERSINFO[0]}`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "bash=${BASH_VERSION}"
if [[ "${BASH_VERSINFO[0]}" -lt 4 ]]; then
  echo "hace falta Bash 4 o posterior" >&2
  exit 1
fi
echo "version ok"
```

### Práctica 40. Desinstalar con rastro

**Objetivo.** Quitar lo desplegado y dejar un log de lo que se retiró.

**Conceptos.** Inventario previo, `rm` acotado.

**Preparación.** `bin/hola.sh` y `datos/app.conf` de las prácticas anteriores.

**Tareas.** Con `-n` lista. Sin `-n` mueve esos dos archivos a `papelera` y anota en `logs/desinstalar.log`.

**Criterio de éxito.** Tras desinstalar, los archivos no están en su sitio original y el log nombra cada uno.

**Pistas.** No borres todo `bin`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
dry=0
[[ "${1:-}" == "-n" ]] && dry=1
mkdir -p papelera logs
for archivo in bin/hola.sh datos/app.conf; do
  [[ -e "$archivo" ]] || continue
  if [[ "$dry" -eq 1 ]]; then
    echo "quitar $archivo"
  else
    mv -- "$archivo" "papelera/$(basename "$archivo")"
    echo "$(date +'%F %T') quitado $archivo" >> logs/desinstalar.log
  fi
done
```

## Prácticas 41 a 46. Seguridad local

### Práctica 41. Archivos world-writable

**Objetivo.** Listar archivos del laboratorio escribibles por todos.

**Conceptos.** `find -perm`, informe.

**Preparación.** `touch tmp/abierto.txt && chmod 666 tmp/abierto.txt`.

**Tareas.** Imprime las rutas con escritura para otros. No cambies permisos.

**Criterio de éxito.** `tmp/abierto.txt` aparece. Un archivo `644` no aparece.

**Pistas.** `find laboratorio -type f -perm -0002`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
find . -type f -perm -0002 -print
```

### Práctica 42. Secretos en scripts

**Objetivo.** Detectar asignaciones de secretos en scripts del laboratorio.

**Conceptos.** `grep -R`, patrones, solo lectura.

**Preparación.** Crea `bin/malo.sh` con la línea `PASSWORD=cambiame`.

**Tareas.** Busca `PASSWORD=`, `API_KEY=` y `SECRET=` bajo `bin`. Imprime archivo y línea.

**Criterio de éxito.** `bin/malo.sh` aparece. Un script sin esos patrones no aparece.

**Pistas.** `grep -nE 'PASSWORD=|API_KEY=|SECRET='`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
grep -R -nE 'PASSWORD=|API_KEY=|SECRET=' bin || true
```

### Práctica 43. Endurecer PATH y umask

**Objetivo.** Arrancar un script con entorno acotado.

**Conceptos.** `umask`, `PATH`.

**Preparación.** Ninguna extra.

**Tareas.** El script fija `umask 027` y un `PATH` explícito, crea `tmp/nuevo.txt` e imprime `umask` y los permisos.

**Criterio de éxito.** El archivo nuevo no es escribible por todos.

**Pistas.** `umask` sin argumentos muestra la máscara.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 027
PATH="/usr/bin:/bin:/usr/sbin:/sbin"
export PATH
mkdir -p tmp
: > tmp/nuevo.txt
echo "umask=$(umask)"
ls -l tmp/nuevo.txt
```

### Práctica 44. Integridad SHA-256

**Objetivo.** Crear y verificar un manifiesto de `datos`.

**Conceptos.** Checksum, comparación.

**Preparación.** Archivos en `datos`.

**Tareas.** `crear` escribe `logs/datos.sha256`. `verificar` recalcula y compara.

**Criterio de éxito.** Tras modificar un archivo, `verificar` sale con 1.

**Pistas.** Ordena las rutas para que el manifiesto sea estable.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
manifiesto="logs/datos.sha256"
suma() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1"
  else
    shasum -a 256 "$1"
  fi
}
crear() {
  mkdir -p logs
  : > "$manifiesto"
  while IFS= read -r -d '' archivo; do
    suma "$archivo" >> "$manifiesto"
  done < <(find datos -type f -print0)
}
verificar() {
  tmp="$(mktemp)"
  trap 'rm -f "$tmp"' EXIT
  : > "$tmp"
  while IFS= read -r -d '' archivo; do
    suma "$archivo" >> "$tmp"
  done < <(find datos -type f -print0)
  if ! cmp -s "$manifiesto" "$tmp"; then
    echo "integridad distinta" >&2
    exit 1
  fi
  echo "integridad ok"
}
case "${1:-}" in
  crear) crear ;;
  verificar) verificar ;;
  *) echo "uso: $0 crear|verificar" >&2; exit 2 ;;
esac
```

### Práctica 45. Usuarios y shells

**Objetivo.** Listar cuentas locales y su shell, en modo lectura.

**Conceptos.** `/etc/passwd`, `awk`.

**Preparación.** Laboratorio Linux o macOS con `dscl` no es necesario: usa `/etc/passwd` si existe.

**Tareas.** Imprime usuario y shell. Marca las cuentas cuyo shell no es `nologin` ni `false`.

**Criterio de éxito.** El informe no modifica ninguna cuenta.

**Pistas.** `awk -F: '{ print $1, $7 }' /etc/passwd`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
[[ -r /etc/passwd ]] || { echo "no hay /etc/passwd" >&2; exit 1; }
awk -F: '{
  marca = ($7 ~ /(nologin|false)$/) ? "sistema" : "interactiva"
  printf "%s %s %s\n", $1, $7, marca
}' /etc/passwd
```

### Práctica 46. authorized_keys de laboratorio

**Objetivo.** Inventariar un `authorized_keys` de prueba, sin tocar el del usuario real.

**Conceptos.** Lectura, campos de clave pública.

**Preparación.** Crea `datos/authorized_keys` con una línea de ejemplo que empiece por `ssh-ed25519 AAAA comentario`.

**Tareas.** Imprime el tipo de clave y el comentario. Ignora líneas vacías y comentarios.

**Criterio de éxito.** No lee `$HOME/.ssh/authorized_keys`.

**Pistas.** `while read -r tipo resto`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
archivo="datos/authorized_keys"
[[ -f "$archivo" ]] || { echo "falta $archivo" >&2; exit 1; }
while IFS= read -r linea; do
  [[ -z "$linea" || "$linea" == \#* ]] && continue
  tipo="${linea%% *}"
  comentario="${linea##* }"
  echo "tipo=$tipo comentario=$comentario"
done < "$archivo"
```

## Prácticas 47 a 50. Monitoreo

### Práctica 47. Snapshot de recursos

**Objetivo.** Guardar un snapshot de disco y carga.

**Conceptos.** `df`, `date`, detección de sistema.

**Preparación.** `mkdir -p logs`.

**Tareas.** Añade a `logs/snapshot.log` la fecha, el uso de disco y la carga media si se puede leer.

**Criterio de éxito.** Cada ejecución añade un bloque nuevo.

**Pistas.** Linux: `/proc/loadavg`. macOS: `sysctl -n vm.loadavg`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
mkdir -p logs
{
  echo "fecha=$(date +'%F %T')"
  df -P "$PWD" | awk 'NR==2 { print "disco="$5 }'
  if [[ -r /proc/loadavg ]]; then
    awk '{ print "carga="$1 }' /proc/loadavg
  elif command -v sysctl >/dev/null; then
    echo "carga=$(sysctl -n vm.loadavg)"
  else
    echo "carga=no disponible"
  fi
} | tee -a logs/snapshot.log
```

### Práctica 48. Vigilar un proceso

**Objetivo.** Comprobar si un PID de laboratorio sigue vivo.

**Conceptos.** `ps -p`, código de salida.

**Preparación.** Lanza `sleep 30 &` y guarda `$!`.

**Tareas.** Recibe un PID. Si vive, imprime `vivo`. Si no, sale con 1.

**Criterio de éxito.** Con el PID de `sleep`, imprime `vivo`. Con un PID inventado, falla.

**Pistas.** `[[ "$1" =~ ^[0-9]+$ ]]`.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
pid="${1:-}"
[[ "$pid" =~ ^[0-9]+$ ]] || { echo "uso: $0 pid" >&2; exit 2; }
if ps -p "$pid" >/dev/null 2>&1; then
  echo "vivo pid=$pid"
else
  echo "no está pid=$pid" >&2
  exit 1
fi
```

### Práctica 49. Alerta por umbral

**Objetivo.** Escribir una alerta si el disco supera un porcentaje.

**Conceptos.** Umbral, log, código 1.

**Preparación.** Reutiliza la lectura de `df` de la práctica 28.

**Tareas.** Recibe el umbral. Si se supera, añade una línea a `logs/alertas.log` y sale con 1.

**Criterio de éxito.** Con umbral 1 aparece una alerta. Con umbral 100, el log no crece.

**Pistas.** No borres el log en cada ejecución.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
umbral="${1:-90}"
uso="$(df -P "$PWD" | awk 'NR==2 { gsub("%","",$5); print $5 }')"
if [[ "$uso" -ge "$umbral" ]]; then
  mkdir -p logs
  echo "$(date +'%F %T') disco=${uso}% umbral=${umbral}%" >> logs/alertas.log
  exit 1
fi
echo "disco=${uso}% ok"
```

### Práctica 50. Panel de salud

**Objetivo.** Reunir disco, proceso opcional y último backup en un solo informe.

**Conceptos.** Funciones, composición de prácticas anteriores.

**Preparación.** Un backup y, si quieres, un `sleep` en segundo plano.

**Tareas.** Imprime `disco=`, `backup=` y, si se pasa un PID, `proceso=vivo|ausente`. Si el disco supera 90, el código final es 1.

**Criterio de éxito.** El informe es legible y el código refleja el umbral de disco.

**Pistas.** Reutiliza funciones cortas; no copies cincuenta líneas sin nombre.

**Solución.**

```bash
#!/usr/bin/env bash
set -euo pipefail
uso_disco() {
  df -P "$PWD" | awk 'NR==2 { gsub("%","",$5); print $5 }'
}
ultimo_backup() {
  shopt -s nullglob
  local copias=(backups/20*)
  if [[ ${#copias[@]} -eq 0 ]]; then
    echo "ninguno"
  else
    echo "${copias[${#copias[@]}-1]}"
  fi
}
estado=0
uso="$(uso_disco)"
echo "disco=${uso}%"
echo "backup=$(ultimo_backup)"
if [[ $# -ge 1 ]]; then
  if ps -p "$1" >/dev/null 2>&1; then
    echo "proceso=vivo"
  else
    echo "proceso=ausente"
    estado=1
  fi
fi
if [[ "$uso" -ge 90 ]]; then
  echo "alerta=disco" >&2
  estado=1
fi
exit "$estado"
```

## Buenas prácticas

**Shebang de Bash y opciones al inicio.** `#!/usr/bin/env bash` y, si el script lo admite, `set -euo pipefail`.

**Comillas en cada expansión.** `"$variable"`, `"$@"` y `"${array[@]}"`.

**Comprobar antes de actuar.** Un directorio, un argumento obligatorio y un comando externo se validan. El error va a `stderr`.

**Dry-run antes de borrar o sincronizar.** `-n` muestra el efecto. `--delete` y `rm` solo después de leer esa simulación.

**Papelera de laboratorio.** Mover es reversible. Vaciar exige una confirmación explícita.

**Idempotencia.** La segunda ejecución no debe romper lo que la primera dejó bien.

**Lock en tareas repetibles.** `mkdir` o `flock` evitan dos mantenimientos a la vez.

**Secretos fuera del script.** Un archivo `600` o el entorno. Nunca una contraseña en el repositorio.

**No parsear `ls`.** Glob, `find -print0` o un array.

**Dejar rastro.** Log con fecha, `bash -x` cuando algo falla, y un mensaje que nombre el archivo o el argumento.

## Glosario

| Término | En este documento |
| --- | --- |
| Shell | Programa que interpreta comandos y lanza procesos. |
| Bash | Shell de GNU, compatible con `sh` y con extensiones propias. |
| Shebang | Primera línea `#!` que elige el intérprete del script. |
| Builtin | Comando interno del shell: `cd`, `export`, `[[ ]]`. |
| Entorno | Variables que un proceso hereda y puede pasar a sus hijos. |
| Expansión | Sustitución que Bash hace antes de ejecutar. |
| Globbing | Expansión de comodines contra nombres de archivo. |
| Tubería | Conexión de la salida de un proceso con la entrada del siguiente. |
| Código de salida | Número que deja un comando al terminar. Cero es éxito. |
| Dry-run | Ejecución que muestra el efecto sin aplicarlo. |
| Idempotente | Operación que, repetida, deja el mismo estado. |
| Lock | Mecanismo que impide dos ejecuciones simultáneas. |
| `pipefail` | Opción que hace fallar la tubería si falla cualquier tramo. |
| `trap` | Orden de ejecutar comandos ante una señal o al salir. |
| World-writable | Archivo o directorio con escritura para todos los usuarios. |
| Snapshot | Muestra puntual del estado de disco, carga o proceso. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. Los diagramas salen de `diagramas/mermaid/bash`. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-bash-pdf.sh
```

Hacen falta Pandoc, Google Chrome, Node, `puppeteer-core` y `@mermaid-js/mermaid-cli`. El PDF queda en `docs/bash.pdf`.

:::
