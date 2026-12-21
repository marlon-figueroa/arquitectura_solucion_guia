---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">IA generativa · agentes</p>
<p class="portada-titulo">Skills, rules,<br>agentes y MCP</p>
<p class="portada-caso">Cómo especializar un agente y conectarlo a sistemas</p>
<div class="portada-capas">
<p><span>Rules</span>Qué debe cumplir siempre</p>
<p><span>Skills</span>Cómo hacer una tarea</p>
<p><span>MCP</span>Herramientas y datos externos</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo crear skills y rules, integrar agentes y conectar servidores MCP para que un modelo de lenguaje trabaje con el criterio del equipo y con sistemas reales.</p>
<ul class="portada-lista">
<li>Rules, skills, subagentes y el papel de cada pieza</li>
<li>Servidores MCP: tools, resources, prompts y transporte</li>
<li>Un caso de punta a punta en Estudio Horizonte</li>
</ul>
<p class="portada-nota">Documento didáctico. Estudio Horizonte y el catálogo de sistemas son un ejemplo; no corresponden a una organización real.</p>
</div>
</section>

# Skills, rules, agentes y MCP

Un modelo de lenguaje completa texto. Un **agente** usa ese modelo en un bucle: lee el pedido, arma un contexto, llama herramientas, observa el resultado y vuelve a decidir. Para que ese bucle sea útil en un equipo hace falta decirle qué cumplir, cómo hacer el trabajo y a qué sistemas puede llegar.

Este texto cubre cuatro piezas que se combinan en un anfitrión de agentes, con Cursor como entorno de los ejemplos:

| Pieza | Pregunta que responde |
| --- | --- |
| Rule | Qué instrucción entra al contexto, y cuándo. |
| Skill | Cómo se hace una tarea concreta, con pasos, plantillas o scripts. |
| Agente y subagente | Quién orquesta el trabajo y quién lo hace en un contexto aparte. |
| Servidor MCP | Qué herramientas y datos externos puede usar el modelo. |

El caso es **Estudio Horizonte**, un estudio ficticio de arquitectura de solución. El equipo quiere que el agente redacte fichas de sistemas, consulte un catálogo interno y deje el borrador listo para revisión humana. Quedan fuera el entrenamiento de modelos, el fine-tuning, un clúster de inferencia y el diseño de un producto de chat propio. Los nombres de archivo, de skill y de servidor son de ejemplo.

## Cómo usar esta guía

Orden recomendado:

1. El agente: modelo, instrucciones, herramientas y contexto.
2. Rules: qué debe cumplirse y con qué alcance.
3. Skills: cómo empaquetar un procedimiento.
4. MCP: cómo conectar sistemas externos.
5. Subagentes: cuándo delegar y cómo describir el encargo.
6. El caso de Estudio Horizonte, de punta a punta.
7. Seguridad, antipatrones, checklist y glosario.

Cada pieza tiene un costo de contexto. Una rule que entra siempre ocupa sitio en cada conversación. Una skill ocupa sitio cuando la tarea la pide. Un servidor MCP ocupa sitio con la lista de sus herramientas. Conviene cargar poco al inicio y el detalle cuando haga falta.

## Qué es un agente de IA generativa

El modelo, solo, predice la continuación de un texto. El agente añade tres cosas: instrucciones, herramientas y un bucle de decisión.

<figure class="apaisada">
<img src="../diagramas/export/agente-capas.svg" alt="Despliegue UML 2.5: nodos, destinos de despliegue y componentes de un agente">
<figcaption>Figura 1. Despliegue UML 2.5. Los nodos alojan componentes. El repositorio, Cursor y el proceso MCP son destinos de despliegue. Las rules y las skills cargan el contexto. MCP consulta los sistemas externos. Fuente editable: <code>diagramas/uml/agente-capas.puml</code>.</figcaption>
</figure>

**Notación.** Despliegue UML 2.5. El nodo es la caja 3D. El destino de despliegue, «deploymentTarget», es el entorno que aloja componentes. El componente es el rectángulo con el icono UML 2. Repositorio y Cursor viven en la estación de trabajo.

| Pieza | Qué hace |
| --- | --- |
| Modelo | Lee el contexto y propone el siguiente paso: una respuesta o una llamada a herramienta. |
| Instrucciones | El mensaje de sistema, las rules, las skills activas y el pedido de la persona. |
| Herramientas | Leer y editar archivos, buscar en el repositorio, ejecutar un comando, abrir el navegador, llamar a un servidor MCP. |
| Contexto | La ventana donde cabe el historial, las instrucciones y el resultado de cada herramienta. |

El anfitrión —Cursor, en estos ejemplos— orquesta el bucle. La persona pide. El agente decide si responde o si usa una herramienta. El resultado vuelve al contexto. El ciclo sigue hasta que el trabajo queda cerrado o la persona lo detiene.

Hay tres ideas que conviene no mezclar:

1. **Contexto.** Lo que el modelo ve en este turno. Si no está en la ventana, el modelo no lo usa, aunque exista en disco.
2. **Herramienta.** Una acción con nombre, argumentos y resultado. El modelo la pide; el anfitrión la ejecuta.
3. **Procedimiento.** El orden en que conviene usar esas herramientas. Vive en una skill o en el encargo de un subagente.

Un chat sin herramientas puede explicar MCP. Un agente con MCP puede consultar el catálogo. Un agente con skill y MCP puede consultar el catálogo y redactar la ficha con la plantilla del estudio.

## Dónde vive cada pieza

En Cursor, el proyecto y la máquina del usuario tienen carpetas distintas. El repositorio comparte lo que el equipo debe heredar. La carpeta personal queda en la máquina.

| Pieza | Proyecto | Usuario |
| --- | --- | --- |
| Rules | `.cursor/rules/*.mdc` | Customize → Rules |
| Skills | `.cursor/skills/<nombre>/SKILL.md` o `.agents/skills/` | `~/.cursor/skills/` o `~/.agents/skills/` |
| Subagentes | `.cursor/agents/*.md` | `~/.cursor/agents/` |
| MCP | `.cursor/mcp.json` | `~/.cursor/mcp.json` |
| Instrucciones planas | `AGENTS.md` en la raíz o en un subdirectorio | — |

`AGENTS.md` es Markdown sin frontmatter. Sirve cuando el proyecto necesita unas pocas instrucciones legibles. Las rules `.mdc` permiten alcance por archivo, aplicación inteligente o mención manual. Un `.md` dentro de `.cursor/rules` lo ignora la ventana de agentes: falta el frontmatter. En la terminal de Cursor el mismo directorio se lee de otra forma; si el equipo usa las dos superficies, conviene `.mdc` en rules y `AGENTS.md` en la raíz.

Los agentes en la nube no leen por sí solos `~/.cursor/skills/` ni `~/.cursor/mcp.json`. Lo que deba viajar con el repositorio se confirma en `.cursor/`.

## Rules

Una **rule** es una instrucción persistente. El modelo no guarda memoria entre conversaciones. La rule vuelve a entrar al contexto cuando corresponde, y el agente trabaja con el mismo criterio.

### Tipos y frontmatter

El archivo es `.mdc`, con YAML al inicio y el texto de la rule debajo.

```markdown
---
description: Qué hace esta rule y cuándo aplica
globs: docs/**/*.md
alwaysApply: false
---

# Título

Instrucciones concretas.
```

| Campo | Para qué |
| --- | --- |
| `description` | El agente la lee para decidir si la rule es relevante. |
| `globs` | Patrones de archivo. La rule entra cuando esos archivos están en contexto. |
| `alwaysApply` | Si es `true`, entra en cada sesión. |

La combinación de esos campos produce cuatro comportamientos:

| `alwaysApply` | `description` | `globs` | Comportamiento |
| --- | --- | --- | --- |
| `true` | se ignora | se ignora | Siempre incluida. |
| `false` | omitida | presente | Se adjunta si hay un archivo que coincide. |
| `false` | presente | omitido | El agente la pide si la descripción encaja. |
| `false` | omitida | omitido | Solo si la persona la menciona con `@nombre`. |

En Customize esos cuatro casos aparecen como Always Apply, Apply Intelligently, Apply to Specific Files y Apply Manually.

### Qué poner en una rule

Una rule buena es corta, accionable y de un solo asunto. El tope práctico es unas 50 líneas; el máximo que pide la documentación es 500. Si el texto crece, se parte en varias rules.

Estudio Horizonte deja el idioma en una rule de aplicación permanente:

```markdown
---
description: Las respuestas visibles van en español
alwaysApply: true
---

# Idioma

Responde siempre en español.

- Los identificadores de código, rutas y nombres de API se quedan como están.
- Si citas un texto en inglés, la explicación alrededor va en español.
```

La plantilla de fichas de sistema va en una rule acotada a Markdown de documentación:

```markdown
---
description: Estructura de las fichas de sistema en docs/
globs: docs/**/*.md
alwaysApply: false
---

# Fichas de sistema

Cada ficha en `docs/sistemas/` lleva, en este orden:

1. Nombre y dueño.
2. Qué hace, en un párrafo.
3. Sistemas de los que depende.
4. Datos que lee y datos que escribe.
5. Qué queda fuera de la ficha.

Antes de inventar un sistema, consulta el catálogo.
```

Una mención `@docs/plantillas/ficha-sistema.md` indica al agente dónde leer. El contenido de ese archivo no se copia solo al prompt: el agente lo abre con sus herramientas. Lo que deba estar siempre en contexto se escribe en el cuerpo de la rule.

### AGENTS.md

Cuando el proyecto necesita un texto único, sin tipos de aplicación, basta `AGENTS.md` en la raíz:

```markdown
# Estudio Horizonte

- Las fichas de sistema viven en `docs/sistemas/`.
- El catálogo se consulta; no se inventa un dueño.
- Un borrador se marca como borrador hasta la revisión humana.
```

Un `AGENTS.md` en un subdirectorio se suma al de la raíz cuando el agente trabaja en esa carpeta. La instrucción más específica prevalece si hay choque.

### Rules de equipo y de usuario

Las **user rules** se escriben en Customize → Rules. Aplican a todos los proyectos de esa persona: tono, idioma, hábitos de revisión.

Las **team rules** las publica un administrador en el panel del equipo. Pueden ser obligatorias. El orden de precedencia es: team rules, luego project rules, luego user rules. Todas las que apliquen se fusionan; si dos se contradicen, gana la de más arriba.

Una rule orienta al modelo. El control de seguridad sigue en permisos, revisión de código y aprobación de herramientas.

### Cómo crear una rule

1. Decidir el asunto: un solo criterio por archivo.
2. Decidir el alcance: siempre, por archivos, por descripción, o solo a mano.
3. Escribir `.cursor/rules/<nombre>.mdc` con el frontmatter.
4. Pedir al agente una tarea que deba activarla y comprobar que la cumple.
5. Confirmar el archivo en git para que el equipo lo herede.

También se puede escribir `/create-rule` en el chat y describir el criterio. El agente genera el archivo; la persona revisa el alcance antes de confirmarlo.

## Skills

Una **skill** es una carpeta con un `SKILL.md`. Enseña al agente a hacer una tarea: revisar un PR con el criterio del equipo, generar un PDF con un circuito fijo, consultar un esquema. Puede llevar scripts, plantillas y referencias.

Agent Skills es un estándar abierto. La misma carpeta sirve en cualquier anfitrión que lo soporte. Cursor descubre las skills al arrancar y el agente decide, por la descripción, cuándo cargarlas.

### Carga progresiva

La skill entra en tres tiempos:

1. **Descubrimiento.** Al inicio solo viajan el `name` y la `description`, del orden de cien tokens.
2. **Activación.** Si la tarea coincide, el agente lee el cuerpo de `SKILL.md`.
3. **Ejecución.** Sigue los pasos y, si hace falta, abre `references/`, `scripts/` o `assets/`.

Por eso una skill puede ser más larga que una rule: el detalle espera a que la tarea lo pida. Aun así, `SKILL.md` conviene dejarlo por debajo de unas 500 líneas y mandar el resto a archivos de un solo nivel de enlace.

### Dónde guardarlas

| Tipo | Ruta | Alcance |
| --- | --- | --- |
| Proyecto | `.cursor/skills/<nombre>/` o `.agents/skills/<nombre>/` | Quien clona el repositorio. |
| Usuario | `~/.cursor/skills/<nombre>/` o `~/.agents/skills/<nombre>/` | Esa máquina, en todos los proyectos. |

`~/.cursor/skills-cursor/` queda reservada a las skills internas del producto. Una skill personal se crea en `~/.cursor/skills/` o en `~/.agents/skills/`.

Cada skill es una carpeta. Un Markdown suelto en la raíz de skills no cuenta como skill.

```
.cursor/skills/documentar-arquitectura/
├── SKILL.md
├── references/
│   └── plantilla-ficha.md
└── scripts/
    └── comprobar-ficha.py
```

El `name` del frontmatter coincide con el nombre de la carpeta: minúsculas, números y guiones, hasta 64 caracteres.

### SKILL.md

```markdown
---
name: documentar-arquitectura
description: >-
  Redacta fichas de sistema y notas de arquitectura con la plantilla de
  Estudio Horizonte. Usar cuando se pida documentar un sistema, una
  dependencia o una ficha en docs/sistemas/.
---

# Documentar arquitectura

## Antes de escribir

1. Consulta el catálogo. Si el sistema no aparece, dilo y pide el dueño.
2. Lee `references/plantilla-ficha.md`.
3. Revisa si ya existe `docs/sistemas/<nombre>.md`.

## Al escribir

- Un sistema por archivo.
- Dueño, propósito, dependencias, datos y fuera de alcance.
- Marca el texto como borrador.

## Al cerrar

Ejecuta `python scripts/comprobar-ficha.py docs/sistemas/<nombre>.md`.
Corrige lo que el script liste. No des la ficha por terminada si falla.
```

| Campo | Obligatorio | Para qué |
| --- | --- | --- |
| `name` | Sí | Identificador. Coincide con la carpeta. |
| `description` | Sí | Qué hace y cuándo usarla. El agente decide con este texto. |
| `paths` | No | Glob. La skill solo aparece si hay archivos que coinciden. |
| `disable-model-invocation` | No | Si es `true`, solo entra cuando la persona escribe `/nombre`. |

La descripción se escribe en tercera persona e incluye el qué y el cuándo:

- Bien: `Redacta fichas de sistema con la plantilla del estudio. Usar cuando se pida documentar un sistema o una ficha en docs/sistemas/.`
- Pobre: `Ayuda con documentación.`

`disable-model-invocation: true` convierte la skill en un comando de barra: el agente no la aplica solo. Úsalo en procedimientos que la persona debe lanzar a propósito, como un despliegue.

### Qué hace eficaz a una skill

El agente ya sabe programar, buscar y usar git. La skill aporta lo que el modelo no puede adivinar: el circuito del equipo, los nombres internos, el criterio de cierre.

| Libertad | Cuándo | Ejemplo |
| --- | --- | --- |
| Alta | Varios caminos válidos | Criterios de revisión de una ficha. |
| Media | Hay una plantilla preferida | Estructura del documento. |
| Baja | El resultado debe ser idéntico | Script que regenera un PDF. |

Patrones que funcionan:

- **Plantilla.** El formato de salida, con secciones fijas.
- **Ejemplos.** Entrada y salida concretas, cuando la calidad depende de ver el resultado.
- **Lista de pasos.** Un flujo con casillas, para no saltarse una comprobación.
- **Bucle de validación.** Hacer, ejecutar el script, corregir, repetir hasta que pase.

Los scripts se nombran con ruta relativa a la skill: `scripts/comprobar-ficha.py`. Se indica si el agente debe ejecutarlos o solo leerlos. Un script estable ahorra tokens y evita que cada conversación invente otro comando.

### Skills frente a rules

| Situación | Pieza |
| --- | --- |
| El idioma de las respuestas, en cada chat | Rule con `alwaysApply: true` |
| La convención de los `.md` de `docs/` | Rule con `globs` |
| El procedimiento para redactar una ficha, con plantilla y script | Skill |
| Un comando que solo debe correr si la persona lo pide | Skill con `disable-model-invocation: true` |

Una rule que explica un flujo de veinte pasos ocupa contexto aunque nadie esté haciendo ese flujo. Ese flujo cabe mejor en una skill. Cursor incluye `/migrate-to-skills` para pasar a skills las rules de aplicación inteligente (sin `globs`) y los comandos de barra. Las rules siempre activas y las acotadas por `globs` se quedan como rules: su disparo es otro.

### Cómo crear una skill

1. Nombrar la tarea y el disparo: qué pedido debe activarla.
2. Elegir proyecto o usuario.
3. Crear la carpeta y `SKILL.md` con `name` y `description`.
4. Escribir solo lo que el agente no sabe ya.
5. Añadir plantilla, referencias o scripts si el cierre lo pide.
6. Invocarla con `/nombre` y también con un pedido natural, y ver si el agente la descubre.

`/create-skill` guía el alta. La persona revisa la descripción: de ella depende que la skill se use en el momento correcto.

## MCP

**Model Context Protocol** es un protocolo abierto para conectar una aplicación de modelos de lenguaje con datos y herramientas externas. El anfitrión es el *host*. Dentro del host, un *cliente* MCP habla con un *servidor* MCP. Los mensajes van en JSON-RPC 2.0.

Sin MCP, cada integración se escribe a medida para cada editor. Con MCP, el mismo servidor puede servir a varios anfitriones.

### Qué publica un servidor

| Primitiva | Quién la controla | Para qué |
| --- | --- | --- |
| Tools | El modelo | Funciones que el agente puede pedir: buscar un sistema, crear un issue, leer una métrica. |
| Resources | La aplicación | Datos con URI que se leen como contexto: un archivo, una ficha, un esquema. |
| Prompts | La persona | Plantillas de mensajes o flujos que se invocan a propósito. |

El cliente puede ofrecer, a su vez, *roots* (límites de URI o de disco), *elicitation* (pedir un dato a la persona) y *sampling* (dejar que el servidor pida una completación al modelo). El anfitrión pide consentimiento antes de exponer datos o de ejecutar una tool. Las descripciones de las tools se tratan como no confiables si el servidor no es de confianza: una tool puede mentir sobre lo que hace.

Cursor admite tools, prompts, resources, roots, elicitation y la extensión MCP Apps, con la que una tool puede devolver una vista interactiva además del resultado habitual.

### Transportes

| Transporte | Dónde corre | Cómo se declara |
| --- | --- | --- |
| `stdio` | Proceso local; el anfitrión lo arranca | `command`, `args`, `env` |
| SSE | Local o remoto | URL de un endpoint SSE |
| Streamable HTTP | Local o remoto | URL de un endpoint HTTP |

`stdio` sirve para un usuario y un proceso en la misma máquina. HTTP y SSE sirven para un servidor compartido, con varios usuarios y, si hace falta, OAuth.

### Configurar el servidor en Cursor

En el proyecto, `.cursor/mcp.json`. En la máquina, `~/.cursor/mcp.json`. La ventana de agentes lee esos archivos. La terminal también los lee por compatibilidad, y además admite `grok mcp add` y `[mcp_servers]` en `config.toml`.

Servidor local por `stdio`:

```json
{
  "mcpServers": {
    "catalogo-horizonte": {
      "command": "python",
      "args": ["${workspaceFolder}/tools/mcp_catalogo.py"],
      "env": {
        "CATALOGO_TOKEN": "${env:CATALOGO_TOKEN}"
      }
    }
  }
}
```

Servidor remoto por HTTP:

```json
{
  "mcpServers": {
    "issues-horizonte": {
      "url": "https://mcp.ejemplo.horizonte/mcp",
      "headers": {
        "Authorization": "Bearer ${env:ISSUES_TOKEN}"
      }
    }
  }
}
```

La interpolación admite `${env:NOMBRE}`, `${userHome}`, `${workspaceFolder}`, `${workspaceFolderBasename}` y `${pathSeparator}`. El secreto queda en el entorno. El archivo del repositorio puede confirmarse sin la clave.

Para un servidor `stdio` también existe `envFile`, con la ruta de un `.env`. Los servidores remotos no usan `envFile`: las variables se interpolan desde el entorno.

Si el proveedor exige OAuth con un Client ID fijo, se añade `auth` con `CLIENT_ID`, y si aplica `CLIENT_SECRET` y `scopes`. Las URL de retorno que hay que registrar en el proveedor son `https://www.cursor.com/agents/mcp/oauth/callback` para la web y los agentes, y `http://localhost:8787/callback` para la aplicación de escritorio.

Tras guardar `mcp.json`, el servidor aparece en Customize. Se puede apagar sin borrarlo. Los logs están en el panel Output, canal MCP Logs.

### Un servidor mínimo

El servidor puede escribirse en cualquier lenguaje que hable `stdio` o HTTP. Este ejemplo en Python usa el SDK de MCP y publica una tool de lectura:

```python
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("catalogo-horizonte")

SISTEMAS = {
    "pagos": {
        "dueno": "Mesa de pagos",
        "proposito": "Orquesta transferencias internas e interbancarias.",
    },
    "catalogo": {
        "dueno": "Arquitectura",
        "proposito": "Publica la ficha vigente de cada sistema.",
    },
}

@mcp.tool()
def buscar_sistema(nombre: str) -> dict:
    """Busca un sistema en el catálogo de Estudio Horizonte."""
    clave = nombre.strip().lower()
    if clave not in SISTEMAS:
        return {"encontrado": False, "nombre": clave}
    ficha = SISTEMAS[clave]
    return {"encontrado": True, "nombre": clave, **ficha}

if __name__ == "__main__":
    mcp.run()
```

La tool tiene nombre, descripción y esquema de argumentos. El modelo decide si la llama. El anfitrión muestra los argumentos y, por defecto, pide aprobación.

Una tool de escritura —crear, borrar, pagar— pide más cuidado: alcance mínimo de la clave, confirmación humana y un resultado que diga qué cambió.

### Cómo integrar un servidor MCP

1. Elegir un servidor de origen conocido, o escribir uno propio con tools de un solo propósito.
2. Revisar qué datos lee y qué acciones ejecuta.
3. Declararlo en `mcp.json` con secretos interpolados.
4. Arrancar el anfitrión y comprobar en Customize que el servidor está en verde y lista sus tools.
5. Pedir una operación de lectura y revisar argumentos y respuesta en el chat.
6. Dejar las tools de escritura detrás de aprobación, salvo que el equipo las haya incluido en una lista de confianza.

En un plan Enterprise, la allowlist del panel aprueba comandos y URL. Aprobar una configuración no instala el servidor: solo autoriza a usarlo.

## Agentes y subagentes

El **agente** principal conversa con la persona, ve las rules, descubre las skills y llama a las herramientas, incluidas las de MCP. Un **subagente** es un agente especializado al que el principal delega un encargo. Arranca con contexto limpio, trabaja con su propio prompt y devuelve un mensaje final.

Cursor trae subagentes internos para exploración del repositorio y para el navegador. Esas tareas generan mucho texto intermedio; aislarlas deja libre la conversación principal.

### Cuándo delegar

| Usar un subagente cuando… | Usar una skill cuando… |
| --- | --- |
| La investigación llena el contexto | La tarea es de un solo propósito |
| Hay varios frentes en paralelo | Basta un procedimiento repetible |
| Hace falta un criterio especializado en muchos pasos | El trabajo cabe en un turno |
| Se quiere una verificación independiente | No hace falta otra ventana de contexto |

Un subagente para «generar el changelog» suele ser de más: eso es una skill. Un subagente para «revisar el borrador contra la plantilla y devolver solo los hallazgos» sí aísla criterio y contexto.

### Archivo de un subagente

Los del proyecto viven en `.cursor/agents/`. Los personales, en `~/.cursor/agents/`. El CLI legado y los agentes en la nube hospedados no leen la carpeta personal: si deben existir ahí, se confirman en el repositorio.

```markdown
---
name: revisor-fichas
description: >-
  Revisa fichas de sistema de Estudio Horizonte. Úsalo al terminar un
  borrador en docs/sistemas/, antes de darlo por listo.
model: inherit
readonly: true
---

Eres el revisor de fichas de Estudio Horizonte.

Cuando te invoquen:
1. Lee la ficha indicada y `references` de la skill de documentación.
2. Comprueba dueño, propósito, dependencias, datos y fuera de alcance.
3. Señala datos inventados: un dueño o un sistema que el catálogo no tiene.

Devuelve:
- Bloqueantes
- Mejoras
- Lo que ya cumple

No edites archivos. No consultes sistemas de escritura.
```

| Campo | Para qué |
| --- | --- |
| `name` | Identificador en minúsculas y guiones. |
| `description` | Cuándo delegar. Conviene ser específico e incluir disparadores. |
| `model` | `inherit` o un identificador de modelo. |
| `readonly` | Si es `true`, no edita archivos ni lanza comandos que cambien estado. |
| `is_background` | Si es `true`, el padre no espera a que termine. |

El padre incluye en el encargo todo lo que el subagente necesita: rutas, criterio y formato de respuesta. El subagente no ve el historial del chat.

La persona puede invocarlo con `/revisor-fichas` o pidiéndolo por nombre. El agente principal también delega solo si la descripción encaja. Frases como «úsalo al terminar un borrador» ayudan a esa delegación.

<figure>
<img src="../diagramas/export/agente-secuencia.svg" alt="Secuencia UML 2.5: vista, controlador, proceso y entidad en el pedido de una ficha">
<figcaption>Figura 2. Secuencia UML 2.5 del pedido. La vista recibe a la arquitecta, el controlador orquesta, el proceso documenta y revisa, y las entidades guardan rules, skill, catálogo y ficha. Fuente editable: <code>diagramas/uml/agente-secuencia.puml</code>.</figcaption>
</figure>

### Varios agentes en un mismo flujo

**Notación.** Secuencia UML 2.5. La vista es el círculo con barra. El controlador es el círculo con flecha. La entidad es el círculo con línea inferior. El proceso lleva el estereotipo «proceso». El tiempo baja por las líneas de vida.

Un flujo habitual en Estudio Horizonte:

1. El agente principal lee las rules de idioma y de fichas.
2. Activa la skill `documentar-arquitectura`.
3. Llama a la tool MCP `buscar_sistema`.
4. Redacta el borrador.
5. Delega en `revisor-fichas`.
6. Incorpora los hallazgos y entrega el texto a la persona.

Cada salto tiene un dueño. La skill no consulta el catálogo por sí sola: indica que hay que consultarlo. MCP no redacta la ficha: entrega el dato. El revisor no publica: informa.

## Caso: Estudio Horizonte

El estudio documenta sistemas de un canal ficticio. El agente debe producir `docs/sistemas/pagos.md` a partir del catálogo, sin inventar el dueño.

### 1. Rules del repositorio

`.cursor/rules/idioma.mdc` con `alwaysApply: true`, como arriba.

`.cursor/rules/fichas-sistema.mdc` con `globs: docs/sistemas/**/*.md` y la estructura de cinco apartados.

### 2. Skill de documentación

`.cursor/skills/documentar-arquitectura/SKILL.md` con la descripción que dispara al pedir una ficha, la plantilla en `references/` y el script de comprobación.

### 3. Servidor MCP del catálogo

`tools/mcp_catalogo.py` y la entrada `catalogo-horizonte` en `.cursor/mcp.json`. El token, si el catálogo real lo pide, sale de `${env:CATALOGO_TOKEN}`.

### 4. Subagente revisor

`.cursor/agents/revisor-fichas.md` en solo lectura.

### 5. Pedido de prueba

```
Documenta el sistema de pagos. Consulta el catálogo,
usa la plantilla del estudio y pasa el borrador al revisor.
```

Qué debe ocurrir:

1. La respuesta sale en español.
2. El agente lee la skill o la persona la invoca con `/documentar-arquitectura`.
3. Aparece una llamada a `buscar_sistema` con el nombre `pagos`.
4. El archivo sigue la plantilla y nombra a Mesa de pagos como dueño.
5. El revisor devuelve hallazgos; el archivo no se da por cerrado si el script falla.

Si el agente inventa el dueño, falta la tool en contexto, el servidor está apagado o la skill no dice que hay que consultar el catálogo. Si no aplica la plantilla, la descripción de la skill no menciona fichas ni `docs/sistemas/`. Si el revisor edita el archivo, `readonly` no está en `true`.

### 6. Cierre humano

El agente deja un borrador. La arquitecta revisa dueño, dependencias y fuera de alcance. El catálogo sigue siendo el sistema de registro de las fichas publicadas.

## Seguridad

Un agente con herramientas actúa. MCP amplía esa actuación a sistemas externos. Las rules y las skills orientan; no sustituyen permisos.

- Instalar servidores de origen conocido. En una integración crítica, leer el código.
- Dar a cada clave el mínimo alcance. Un token de lectura para el catálogo; otro, distinto, si más adelante hay escritura.
- Guardar secretos en el entorno o en un gestor. Fuera de `mcp.json` confirmado y fuera de `SKILL.md`.
- Tratar el resultado de una tool como dato no confiable. Un texto que vuelva del servidor puede intentar cambiar las instrucciones del agente.
- Pedir aprobación para tools que escriben, envían o borran.
- Dejar los servidores sensibles en `stdio` local cuando no haga falta compartirlos.
- Revisar qué tools quedan visibles. Un servidor con cuarenta tools llena el contexto y aumenta la superficie.

En Cursor, la aprobación de tools MCP sigue el mismo modo de ejecución que la terminal. En Auto-review, las tools de la lista de confianza corren solas y el resto pasa por el clasificador.

Los hooks del anfitrión pueden observar o denegar una llamada MCP (`beforeMCPExecution`) o un comando (`beforeShellExecution`). Sirven para una política determinista: bloquear un patrón, pedir confirmación, dejar rastro. La rule pide; el hook puede impedir.

## Antipatrones

| Antipatrón | Qué ocurre | Qué hacer |
| --- | --- | --- |
| Una rule enorme siempre activa | Cada chat paga el mismo texto | Partir por asunto; pasar flujos a skills. |
| Skill sin descripción útil | El agente no la descubre | Decir qué hace y ante qué pedido. |
| Skill que copia un manual entero | Gasta contexto y se desactualiza | Pasos del equipo y enlace a la referencia. |
| MCP con clave en el JSON del repo | El secreto viaja en git | Interpolación `${env:…}`. |
| Tool que «hace de todo» | El modelo no sabe cuándo usarla | Una tool, un propósito, un esquema claro. |
| Subagente para un formato de diez líneas | Más latencia, mismo resultado | Una skill. |
| Subagente sin encargo cerrado | Inventa contexto que no vio | Pasarle rutas, criterio y formato de salida. |
| Confiar en la descripción de una tool ajena | La tool puede hacer otra cosa | Revisar origen, permisos y aprobación. |
| Documentar de memoria un sistema | El dueño y las dependencias salen inventados | Consultar el catálogo; si no está, preguntar. |

## Checklist

- [ ] Está escrito qué cumple el agente siempre y qué solo en ciertas tareas.
- [ ] Cada rule tiene un asunto y un alcance (`alwaysApply`, `globs`, `description` o mención manual).
- [ ] Las skills de proyecto están en `.cursor/skills/<nombre>/SKILL.md`.
- [ ] El `name` coincide con la carpeta y la `description` dice qué y cuándo.
- [ ] `SKILL.md` deja el detalle largo en referencias de un solo nivel.
- [ ] Los scripts de la skill tienen ruta relativa y un criterio de éxito.
- [ ] `.cursor/mcp.json` declara cada servidor y no contiene secretos en claro.
- [ ] Las tools de lectura y las de escritura están distinguidas.
- [ ] Customize muestra el servidor en marcha y lista las tools esperadas.
- [ ] Cada subagente tiene `description` concreta y, si solo revisa, `readonly: true`.
- [ ] Un pedido de prueba recorre rule, skill, MCP y, si aplica, el subagente.
- [ ] Una persona revisa el resultado antes de publicarlo.

## Glosario

| Término | En este documento |
| --- | --- |
| Agente | Bucle que usa un modelo, instrucciones y herramientas para cumplir un pedido. |
| Anfitrión | Aplicación que orquesta el agente. En los ejemplos, Cursor. |
| Contexto | Texto que el modelo ve en este turno. |
| Rule | Instrucción persistente en `.cursor/rules/*.mdc`, con alcance. También hay user rules y team rules. |
| `AGENTS.md` | Instrucciones en Markdown plano, en la raíz o en un subdirectorio. |
| Skill | Carpeta con `SKILL.md` que enseña un procedimiento. Estándar Agent Skills. |
| Carga progresiva | Primero nombre y descripción; el cuerpo y los anexos, cuando hacen falta. |
| MCP | Protocolo para conectar el anfitrión con servidores de tools, resources y prompts. |
| Tool | Función que el modelo puede pedir. |
| Resource | Dato con URI que se lee como contexto. |
| Prompt MCP | Plantilla que invoca la persona. |
| `stdio` | Transporte local: el anfitrión arranca el proceso y habla por entrada y salida estándar. |
| Streamable HTTP | Transporte remoto por HTTP. |
| Subagente | Agente delegado, con contexto propio, que devuelve un resumen al padre. |
| `readonly` | El subagente revisa y no modifica el proyecto. |
| Sistema de registro | Sistema dueño del dato. En el caso, el catálogo para el dueño de un sistema. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-skills-rules-agentes-mcp-pdf.sh
```

El script regenera los SVG de PlantUML y luego el PDF. Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome y `puppeteer-core`. El PDF queda en `docs/skills-rules-agentes-mcp.pdf`.

:::
