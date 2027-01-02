---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Arquitectura · TOGAF</p>
<p class="portada-titulo">Manual TOGAF<br>fundamentos e<br>implementación</p>
<p class="portada-caso">Caso didáctico · Banco Horizonte</p>
<div class="portada-capas">
<p><span>ADM</span>Ciclo y fases</p>
<p><span>Dominios</span>Negocio a tecnología</p>
<p><span>Gobierno</span>Capacidad y cambio</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Manual didáctico de TOGAF Standard, 10th Edition: conceptos núcleo, el método ADM, artefactos, gobierno y un ciclo completo aplicado al canal de banca digital de Banco Horizonte.</p>
<ul class="portada-lista">
<li>Fundamentos, el caso, los dominios y el ciclo ADM</li>
<li>Técnicas, fases como sistema, contenido y gobierno</li>
<li>Un ciclo completo con Banco Horizonte</li>
</ul>
<p class="portada-nota">Documento didáctico. TOGAF es marca de The Open Group. Este texto no reproduce el estándar ni sustituye la certificación. Banco Horizonte no es una institución real.</p>
</div>
</section>

# Manual TOGAF: fundamentos e implementación

**TOGAF** es un marco de arquitectura de empresa. Ofrece un vocabulario común, un método para desarrollar y gobernar esa arquitectura, y una forma de guardar lo que se produce. La edición vigente es **TOGAF Standard, 10th Edition**, publicada por The Open Group.

Este manual enseña a usar ese marco. El hilo conductor es **Banco Horizonte**, el mismo banco ficticio de la guía de arquitectura de solución: el cliente inicia sesión, consulta el saldo, transfiere dentro del banco y paga a otro banco. El canal vive en AWS. El core y el libro mayor siguen en el centro de datos y son el sistema de registro.

El texto es original. Cita TOGAF como marco de referencia, igual que la guía de banca cita BIAN. No copia capítulos, tablas ni figuras del estándar. Quien necesite el texto oficial, una evaluación o la certificación debe acudir a The Open Group.

El objetivo es que un equipo pueda recorrer una vuelta completa y dejar rastro de lo que decidió.

## Cómo usar este manual

Orden recomendado:

1. Qué es TOGAF 10 y dónde se sitúa frente a la arquitectura de solución.
2. El caso Banco Horizonte, con actores, recorridos y reglas de dinero.
3. Conceptos núcleo y el mapa de los cuatro dominios.
4. El ciclo ADM, la gestión de requisitos, las iteraciones y las técnicas.
5. El enfoque de sistemas de cada fase, y luego cada fase, de la preliminar a la H, con el recorte de Banco Horizonte.
6. Contenido, repositorio y gobierno.
7. Un ciclo completo del canal, alineado fase a fase.
8. Relación con 4+1, antipatrones, checklist y glosario.

Cada fase responde una pregunta. Un entregable que intenta responder dos preguntas a la vez suele mezclar dominio, solución y operación.

Conviene leer el manual en ese orden la primera vez. Después, cada fase puede consultarse sola: objetivo, entradas, pasos, salida, el ejemplo del Banco Horizonte y el error frecuente.

## Qué es TOGAF 10

TOGAF Standard, 10th Edition se divide en dos bloques.

| Bloque | Qué aporta |
| --- | --- |
| Fundamental Content | Conceptos, el ADM, técnicas, formas de aplicar el método, contenido de arquitectura, y capacidad y gobierno. |
| Series Guides | Cómo configurar ese núcleo para un contexto: empresa digital, capacidades de negocio, sprints, microservicios, seguridad, roles. |

El Fundamental Content se organiza en seis documentos: introducción y conceptos núcleo; Architecture Development Method; técnicas del ADM; aplicación del ADM; Architecture Content; y Enterprise Architecture Capability and Governance.

Este manual recorre el núcleo, en un orden didáctico cercano a esos seis documentos. De las Series Guides toma ideas cuando ayudan al caso: escenarios de negocio, capacidades, un ritmo de entrega por transiciones y un recorte de seguridad e identidad. Quedan fuera el temario de certificación, el inventario completo de guías y cualquier plantilla oficial.

### Correspondencia con el Fundamental Content

| Documento del núcleo | Dónde se trabaja en este manual |
| --- | --- |
| Introducción y conceptos | Conceptos núcleo y mapa BDAT. |
| ADM | Ciclo, requisitos, iteraciones y fases. |
| Técnicas | Principios, interesados, escenarios, gaps, hoja de ruta y preparación. |
| Aplicación del ADM | Alcance, detalle, horizonte, partición y activos reutilizados. |
| Contenido de arquitectura | Entregables, artefactos, building blocks y repositorio. |
| Capacidad y gobierno | Roles, Architecture Board, contratos y conformidad. |

Un equipo puede leer el estándar oficial después de este manual. El orden inverso también sirve, si ya se conoce el vocabulario. Tratar este texto como si fuera el estándar deja fuera matices que solo el documento oficial cubre.

### Qué se adapta y qué se conserva

TOGAF es genérico a propósito. Un banco, un ministerio o una fábrica pueden usarlo. La adaptación ocurre en cuatro sitios:

| Decisión | Qué se adapta | Qué se conserva |
| --- | --- | --- |
| Alcance | Qué unidades y recorridos entran. | Declarar qué queda fuera. |
| Detalle | Hasta dónde baja cada dominio. | Distinguir empresa, solución y software. |
| Entregables | Nombre y formato interno del banco. | Que cada fase cierre un producto revisable. |
| Gobierno | Quién aprueba en ese banco. | Que exista un órgano capaz de aceptar o rechazar. |

En Banco Horizonte se conserva el núcleo: principios, ADM, dueño del dato, contratos y repositorio. Se adapta el vocabulario al canal, al core y a la cámara. Se deja fuera la migración del libro mayor.

### Tres hechos que conviene no mezclar

1. **TOGAF es un marco.** No hay un instalador ni un diagrama obligatorio.
2. **El ADM es un método genérico.** Cada organización decide alcance, detalle, horizonte y activos que reutiliza.
3. **La primera vuelta suele ser la más costosa.** El repositorio aún está vacío. Las siguientes reutilizan principios, bloques y descripciones ya aprobadas.

Un equipo que compra una herramienta de arquitectura y espera que «haga TOGAF» invierte el orden. Primero se acuerda el marco. Después se elige dónde guardar el rastro.

## Arquitectura de empresa y de solución

Una **arquitectura de empresa** recorre la organización: capacidades, procesos, datos, aplicaciones y tecnología, y las relaciones entre ellos. En un banco incluye canales, core, pagos, riesgo, identidad y el centro de datos.

Una **arquitectura de solución** baja a un problema concreto. En este repositorio, esa solución es el canal digital de consulta y pagos. La guía de banca describe esa solución. Este manual usa TOGAF para situarla: qué capacidad del banco habilita, qué dato sigue en el core, qué queda fuera y cómo se gobierna el cambio.

| Nivel | Pregunta | En Banco Horizonte |
| --- | --- | --- |
| Empresa | Qué debe poder hacer el banco y con qué paisaje. | Canales, core, pagos, identidad, riesgo. |
| Solución | Cómo un conjunto de sistemas resuelve un recorrido. | Canal en AWS, core on-premise, cámara. |
| Software | Cómo se parte un servicio por dentro. | Servicio de transferencias, outbox, adaptadores. |

TOGAF pide declarar el alcance. Un canal nuevo que ignore el core, el IdP o la cámara deja un hueco de empresa, aunque el diagrama de componentes se vea completo.

### Paisaje, segmento y capacidad

El **paisaje** es el conjunto de arquitecturas que el banco reconoce en un momento: canales actuales, core, pagos, datos. Un **segmento** es un recorte de ese paisaje: retail digital, por ejemplo. Una **capacidad** es lo que el banco debe poder hacer, con independencia del sistema que hoy lo sostiene.

En este manual, el paisaje de partida incluye core, IdP y canales actuales. El segmento es el canal de consulta y pagos. Las capacidades del alcance son autenticar, consultar posición, transferir dentro del banco y pagar a otro banco.

Trabajar solo a nivel de solución, sin nombrar la capacidad, produce un proyecto de canal que nadie puede situar en el banco. Trabajar solo a nivel de empresa, sin bajar al recorrido, produce un mapa que desarrollo no puede construir.

## El caso Banco Horizonte

Banco Horizonte ofrece un canal digital. El cliente usa la app. El IdP autentica. El core guarda el saldo y escribe el asiento. La cámara liquida el pago a otro banco.

### Actores

| Actor | Papel en el caso |
| --- | --- |
| Cliente | Persona que usa la app. Consulta saldo y ordena pagos de sus cuentas. |
| App móvil | Canal. Presenta el saldo y envía las órdenes. No calcula el libro. |
| IdP del banco | Identidad. Autentica al cliente y emite el token OIDC. |
| Core bancario | Sistema de registro. Reserva, contabiliza y libera fondos. |
| Cámara | Riel interbancario. Acusa, liquida o rechaza el pago a otro banco. |

### Recorridos

1. **Inicio de sesión.** La app lleva al cliente al IdP. El IdP pide un segundo factor y emite un token. El borde comprueba firma, emisor, audiencia y vigencia. El servicio recibe el sujeto y la cuenta; no guarda la contraseña.
2. **Consulta de saldo.** El servicio mira una caché de vida corta. Si el dato sigue vigente, lo devuelve marcado como informativo. Si no, pregunta al core y guarda la respuesta unos segundos. Un débito nunca usa esa caché.
3. **Transferencia interna.** El cliente mueve dinero entre cuentas del mismo banco. El canal valida y llama al core. El core contabiliza el débito y el crédito en la misma operación. La respuesta al cliente espera ese resultado, con un tiempo de espera acotado.
4. **Pago interbancario.** El canal valida, pide al core que reserve los fondos y guarda la orden junto con el pendiente. Responde al cliente que la orden fue aceptada. Una cola entrega ese pendiente al adaptador. Si la cámara no acusa, el mensaje vuelve a la cola y se reintenta con la misma clave. Si los intentos se agotan, el mensaje queda apartado y la orden pasa a revisión: la reserva sigue en el core y nadie contabiliza un segundo cargo. El resultado posterior confirma el débito o libera la reserva.

### Reglas de dinero

1. El canal no escribe el libro mayor. Guarda la orden, la clave de idempotencia y la referencia al asiento que devuelve el core.
2. Toda orden lleva una clave de idempotencia. Si la misma clave vuelve, el canal repite la respuesta ya guardada y el core recibe la misma clave de negocio.
3. El saldo en caché informa. No autoriza un débito.
4. La transferencia interna termina cuando el core contabiliza. El pago interbancario termina cuando la cámara liquida o rechaza. Si los reintentos se agotan, la orden pasa a revisión y la reserva sigue en el core.
5. El número de cuenta que el canal muestra o guarda va enmascarado.
6. Publicar una versión del canal no mueve el libro mayor.

Si una fase contradice una de estas reglas, la fase está mal, no la regla.

## Conceptos núcleo

TOGAF nombra piezas que se repiten en todas las fases. Conviene fijarlas antes de recorrer el ADM.

| Concepto | En este documento |
| --- | --- |
| Interesado | Persona u órgano con una preocupación: cliente, negocio, riesgo, operaciones, core. |
| Preocupación | Lo que ese interesado necesita ver resuelto: un pago sin doble cargo, un token válido. |
| Viewpoint | Convención para construir una vista: qué se dibuja, para quién y con qué notación. |
| Vista | Recorte de la arquitectura para una preocupación, construido con un viewpoint. |
| Principio | Regla estable que orienta decisiones. Aquí, el core es el sistema de registro. |
| Building block | Pieza reutilizable. El ABB describe la capacidad; el SBB, la solución concreta. |
| Baseline | Arquitectura de partida: lo que el banco puede hacer hoy. |
| Target | Arquitectura de llegada: lo que debe poder hacer al cerrar el alcance. |
| Gap | Diferencia entre baseline y target. Nombra una capacidad que falta. |
| Entregable | Documento contractual de una fase: visión, definición, plan. |
| Artefacto | Pieza de trabajo: catálogo, matriz, diagrama. Alimenta un entregable. |
| Repositorio | Lugar donde viven principios, descripciones, bloques y gobierno. |
| Continuum | Espectro de activos, de lo genérico a lo propio del banco. |

### Interesado, preocupación, viewpoint y vista

Un interesado sin preocupación produce un mapa de nombres. Una preocupación sin vista produce una queja. Un viewpoint dice cómo se construye la vista: por ejemplo, «matriz dato–dueño, para riesgo y arquitectura». La vista es el producto concreto de esa convención.

En Banco Horizonte, operaciones tiene la preocupación «qué pasa si cae el enlace al core». El viewpoint útil es un recorte de tecnología: nodos, enlaces y fallo. Entregarles el relato de pantallas deja la preocupación sin respuesta.

| Viewpoint de este manual | Interesado | Qué muestra | Qué deja fuera |
| --- | --- | --- | --- |
| Recorridos del canal | Retail y cliente | Login, saldo, transferencia, pago. | Productos de nube. |
| Matriz dato–dueño | Riesgo y core | Dueño de saldo, orden, token y cuenta. | Pantallas. |
| Catálogo de aplicaciones | Desarrollo | Qué sistema cumple cada capacidad. | Direcciones IP. |
| Despliegue y fallo | Operaciones | Zonas, borde, enlace, centro de datos. | Relato de negocio. |
| Contrato de incremento | Board y desarrollo | Principios, aceptación y rechazo. | Diseño interno del servicio. |

Un viewpoint se acuerda una vez y se reutiliza. Inventar una notación nueva en cada reunión obliga a cada interesado a reaprender el dibujo.

### Building blocks

Un **Architecture Building Block** del caso es «reserva de fondos en el sistema de registro». Un **Solution Building Block** es el adaptador del canal que llama al core por el enlace privado, con la clave de negocio. El primero sobrevive si mañana cambia el producto. El segundo se sustituye.

| Tipo | Qué describe | Ejemplo |
| --- | --- | --- |
| ABB | Capacidad o función, independiente del producto. | Validar token en el borde. |
| SBB | Pieza concreta que se implementa o se compra. | Borde con validación de firma, emisor, audiencia y vigencia. |

Un catálogo que solo lista productos es un inventario. Un catálogo que lista ABB permite cambiar el SBB sin reabrir la capacidad.

### Baseline, target y gap

La baseline de Banco Horizonte no es «no hay sistemas». Hay core, IdP y canales actuales. Falta un canal digital unificado que respete las reglas de dinero. El target describe el canal en marcha: el cliente completa los cuatro recorridos y el canal sigue sin escribir el libro.

El gap nombra la diferencia. «Falta identidad federada» es un gap. «Comprar un API manager» es una decisión posterior de solución.

<figure class="reducida">
<img src="../diagramas/export/togaf-gap.svg" alt="Baseline, gap y target del canal">
<figcaption>Figura 1. Baseline, gap y target. El gap nombra capacidades que faltan. Fuente editable: <code>diagramas/uml/togaf-gap.puml</code>.</figcaption>
</figure>

## Los cuatro dominios

TOGAF reparte la arquitectura de empresa en cuatro dominios, a menudo llamados **BDAT**: negocio, datos, aplicaciones y tecnología. Esta sección es el mapa. El baseline, el target y los gaps de cada dominio se cierran en las fases B, C y D.

<figure class="reducida">
<img src="../diagramas/export/togaf-bdat.svg" alt="Dominios BDAT de Banco Horizonte">
<figcaption>Figura 2. Dominios BDAT. El negocio abre el alcance. Datos y aplicaciones describen información y sistemas. La tecnología dice dónde corre cada pieza. Fuente editable: <code>diagramas/uml/togaf-bdat.puml</code>.</figcaption>
</figure>

| Dominio | Pregunta | Fase | En el canal |
| --- | --- | --- | --- |
| Negocio | Qué capacidades y procesos debe sostener el banco. | B | Autenticar, consultar, transferir, pagar, auditar. |
| Datos | Qué información existe, quién es dueño y cómo se mueve. | C | Cuenta, saldo, orden, clave, asiento. El libro vive en el core. |
| Aplicaciones | Qué sistemas cumplen esas capacidades. | C | App, BFF, consulta, transferencias, IdP, core, cámara. |
| Tecnología | Dónde corre cada pieza y por qué red viaja. | D | AWS en dos zonas, enlace privado, centro de datos. |

Los dominios se recorren en las fases B, C y D, y se vuelven a cruzar cuando aparece un gap o un cambio. Un diagrama de despliegue puede mostrar el almacén de órdenes y aun así omitir que el saldo verdadero sigue en el core.

En la fase C, TOGAF separa datos y aplicaciones. En este caso esa separación importa: la orden es un dato del canal; el asiento es un dato del core. Confundirlos produce un segundo libro.

### Seguridad e identidad como recorte transversal

Identidad, autorización y rastro atraviesan los cuatro dominios. Negocio exige un segundo factor. Datos exige no guardar la contraseña y enmascarar la cuenta. Aplicaciones exige validar el token en el borde. Tecnología exige que no haya camino público hasta las tareas, la caché ni el core.

Un dominio de tecnología que dibuja la nube y omite el IdP deja el canal autenticando por su cuenta. Eso contradice un principio, aunque el diagrama de red esté completo.

## El ADM

El **Architecture Development Method** es el ciclo con el que TOGAF desarrolla y gobierna la arquitectura. Es iterativo: en el conjunto, entre fases y dentro de una fase.

<figure class="adm">
<img src="../diagramas/export/togaf-adm.svg" alt="Ciclo ADM con requisitos en el centro">
<figcaption>Figura 3. Ciclo ADM. La gestión de requisitos atraviesa las fases. La preliminar prepara el marco. Fuente editable: <code>diagramas/uml/togaf-adm.puml</code>.</figcaption>
</figure>

Cada vuelta decide cuatro cosas:

1. El **alcance** de la empresa que se describe.
2. El **detalle** de esa descripción.
3. El **horizonte**, incluidas las transiciones intermedias.
4. Los **activos** que se reutilizan: del repositorio propio o de marcos externos.

En Banco Horizonte, una primera vuelta puede limitarse al canal de consulta y pagos, con detalle de solución, horizonte de tres transiciones, y reutilizar el core y el IdP como bloques ya existentes.

### Decisiones de cada vuelta

| Decisión | Pregunta | En esta vuelta |
| --- | --- | --- |
| Alcance | Qué parte del banco entra. | Canal de consulta y pagos; core, IdP y cámara como sistemas relacionados. |
| Detalle | Hasta dónde se describe. | Solución: capacidades, dueños, aplicaciones, despliegue. |
| Horizonte | Hasta cuándo vale el target. | Canal completo en tres transiciones. |
| Activos | Qué se reutiliza. | Core, IdP, reglas de dinero, guía de banca. |

Una vuelta sin estas cuatro decisiones escritas empieza a crecer sola. Aparece el rediseño del core, o el canal se describe con tanto detalle de código que el Architecture Board deja de ver el banco.

### Gestión de requisitos

La **gestión de requisitos** vive en el centro del ADM. Durante todo el ciclo, los requisitos se identifican, se guardan y se contrastan con cada fase. Un requisito nuevo —por ejemplo, un tope diario distinto por canal— puede devolver el trabajo a la visión, al dominio de negocio o al plan de migración.

| Tipo | Ejemplo en el caso | Dueño |
| --- | --- | --- |
| Negocio | El cliente paga a otro banco desde la app. | Retail. |
| Dinero | Un reintento no cobra dos veces. | Core y arquitectura. |
| Identidad | El canal no guarda la contraseña. | Riesgo. |
| Dato | La cuenta visible va enmascarada. | Riesgo y canal. |
| Operación | Perder el enlace principal no corta el camino al core. | Operaciones. |
| Experiencia | El saldo se muestra al instante cuando la caché está vigente. | Retail. |

Si negocio pide mostrar el saldo al instante, el requisito de experiencia no puede borrar el de dinero. La gestión de requisitos deja esa tensión escrita y la lleva a la fase que corresponda.

Un requisito sin dueño se pierde. Un requisito que contradice un principio no se «prioriza»: se escala al Board.

#### Ciclo de un requisito

1. **Identificar.** Una fase, un incidente o un interesado nombra la necesidad.
2. **Registrar.** Queda escrito el enunciado, el dueño, el origen y el principio afectado.
3. **Contrastar.** Se mira si cabe en el target actual o si exige un gap nuevo.
4. **Asignar.** Se lleva a la fase que puede resolverlo: negocio, datos, aplicaciones, tecnología o plan.
5. **Cerrar o reabrir.** La fase G comprueba el requisito en el incremento. La fase H lo reabre si el mundo cambió.

| Requisito | Origen | Fase que lo resuelve | Estado al cerrar la vuelta |
| --- | --- | --- | --- |
| Clave de idempotencia en toda orden | Principio de dinero | C, datos y aplicaciones | Cerrado en el contrato. |
| Saldo informativo al instante | Retail | C y D | Cerrado, sin autorizar débitos. |
| Tope diario distinto por canal | Retail, más tarde | H, luego B y C | Abierto como cambio. |
| El canal escribe el asiento | Pedido informal | Board | Rechazado: contradice un principio. |

La gestión de requisitos no es un backlog de desarrollo. Es el hilo que impide que una fase cierre un target distinto del que aprobó la visión.

### Iteraciones

TOGAF permite iterar por capacidad, por arquitectura, por transición y por gobierno. Recorrer las nueve fases como una cascada única deja cada fase esperando un documento perfecto.

<figure class="reducida">
<img src="../diagramas/export/togaf-iteraciones.svg" alt="Iteraciones del ADM">
<figcaption>Figura 4. Iteraciones del ADM. Cada una cierra un producto usable. Fuente editable: <code>diagramas/uml/togaf-iteraciones.puml</code>.</figcaption>
</figure>

| Iteración | Fases que pesan | Producto |
| --- | --- | --- |
| Capacidad | Preliminar | Marco, principios, Board y repositorio mínimo. |
| Arquitectura | A a D | Visión y definición de baseline, target y gaps. |
| Transición | E y F | Hoja de ruta y plan de migración. |
| Gobierno | G y H | Conformidad de lo construido y decisión ante el cambio. |

En un banco que nunca ha tenido práctica de arquitectura, la iteración de capacidad puede ser un trabajo propio, corto y explícito. Saltársela deja cada proyecto inventando sus principios.

#### Cómo se encadenan en el caso

1. **Capacidad.** El banco nombra Board, principios y repositorio. Todavía no diseña el canal.
2. **Arquitectura.** Se aprueba la visión y se cierran baseline, target y gaps de los cuatro dominios.
3. **Transición.** Los gaps se agrupan en tres incrementos y se aprueba el plan.
4. **Gobierno.** Cada incremento se acepta o se rechaza. Un cambio de principio devuelve el trabajo a la arquitectura.

Una misma semana puede mezclar gobierno de la transición 1 y arquitectura de un gap nuevo. Lo que no se mezcla es el producto que se cierra: un contrato no sustituye a una visión, y una visión no sustituye a un plan.

### Partición del trabajo

Cuando el paisaje es grande, TOGAF permite partir el trabajo: por segmento, por nivel de detalle o por horizonte. En Banco Horizonte la partición de esta vuelta es el segmento del canal de consulta y pagos. El core, el IdP y la cámara entran como sistemas relacionados, con contrato. No se abre una vuelta paralela para rediseñarlos.

| Partición | Qué entra | Qué espera |
| --- | --- | --- |
| Segmento canal | Cuatro recorridos, AWS, contratos. | Esta vuelta. |
| Core y libro | Sistema de registro. | Se reutiliza. Otra vuelta solo si cambia el principio. |
| Cámara | Sistema externo. | Contrato de acuse, liquidación y rechazo. |
| Otros canales | Sucursal, canales actuales. | Impacto de paisaje, sin rediseño aquí. |

Partir sin declarar la frontera produce dos targets incompatibles: uno donde el canal es dueño del saldo y otro donde lo es el core.

## Técnicas del ADM

TOGAF no impone una herramienta. Sí nombra técnicas que evitan que cada fase invente su propio método. Conviene conocerlas antes de recorrer las fases: la preliminar usa principios, la A usa interesados, la B usa escenarios, y E y F usan gaps y hoja de ruta.

### Principios

Un principio tiene nombre, enunciado, motivo e implicación.

| Principio | Motivo | Implicación |
| --- | --- | --- |
| El core es el sistema de registro. | Un solo lugar contabiliza. | El canal no publica un saldo oficial propio. |
| Un reintento no cobra dos veces. | El dinero no admite duplicar el efecto. | Toda orden y todo adaptador reusan la clave de negocio. |
| La identidad no vive en el canal. | La contraseña y el segundo factor ya tienen dueño. | La app redirige al IdP. El servicio no guarda la contraseña. |
| El dato visible se minimiza. | El canal no necesita el número completo. | La cuenta va enmascarada. |
| El rastro explica; el libro prueba. | Auditoría y contabilidad responden preguntas distintas. | El canal guarda correlación; el core guarda el asiento. |

Un principio sin implicación no se puede comprobar en la fase G.

En la preliminar, el Board aprueba el juego. En la fase A, se confirma si alguno cambia para esta vuelta. En la fase G, cada implicación se convierte en criterio de rechazo. Un principio que nadie usa para aceptar o devolver una entrega es un cartel.

| Momento | Uso del principio «el core es el sistema de registro» |
| --- | --- |
| Preliminar | Se aprueba con su implicación. |
| Fase A | La visión declara que el canal no publica saldo oficial. |
| Fase C | El dueño del saldo es el core. |
| Fase G | Se rechaza una caché que autorice un débito. |
| Fase H | Un pedido de que el canal asiente reabre el ciclo. |

### Mapa de interesados

Cada interesado tiene una preocupación, una vista y un momento de aprobación.

| Interesado | Preocupación | Vista útil | Aprueba |
| --- | --- | --- | --- |
| Cliente | Usar el canal con seguridad. | Recorridos. | Nada del Board; valida la experiencia. |
| Negocio retail | Mover dinero sin doble cargo. | Capacidades y escenarios. | Visión, junto con el Board. |
| Riesgo y cumplimiento | Cumplir identidad y auditoría. | Datos, rastro, identidad. | Principios y desvíos de riesgo. |
| Arquitectura | Cruzar dinero, despliegue y principios. | Definición completa. | Conformidad técnica. |
| Desarrollo del canal | Desplegar sin mover el libro. | Aplicaciones y contratos. | Factibilidad. |
| Operaciones y seguridad | Operar enlace, colas y fallos. | Tecnología y continuidad. | Operabilidad. |
| Core y centro de datos | Conservar el asiento y el enlace. | Datos y contratos. | Contratos con el core. |

El Architecture Board cruza esas preocupaciones antes de aprobar la visión y el plan. Un interesado que solo recibe el PDF al final no pudo corregir su preocupación.

### Escenarios de negocio

Un escenario nombra actores, entorno, resultado y medidas.

**Escenario: inicio de sesión.** El cliente abre la app. La app lo lleva al IdP. El IdP pide el segundo factor y emite un token. El borde comprueba firma, emisor, audiencia y vigencia. El servicio recibe el sujeto. El resultado observable es un canal autenticado, sin que el servicio haya visto la contraseña.

**Escenario: consulta de saldo.** El cliente autenticado pide el saldo. Si la caché está vigente, ve un dato marcado como informativo. Si no, el canal pregunta al core. Un débito posterior ignora esa caché.

**Escenario: transferencia interna.** El cliente autenticado ordena un débito hacia otra cuenta del banco. El canal valida, aplica el tope y llama al core con la clave de negocio. El core asienta débito y crédito. La app muestra el resultado cuando el asiento existe. Un reintento con la misma clave devuelve el resultado ya guardado.

**Escenario: pago a otro banco.** El cliente autenticado ordena un pago. El canal valida y pide reserva. El core reserva. El canal acepta y deja el pendiente. La cola entrega el pendiente al adaptador. La cámara acusa, liquida o rechaza. El resultado observable es el estado final y el rastro, no solo el mensaje de la app.

**Escenario: pago en revisión.** Los reintentos a la cámara se agotan. La orden pasa a revisión. La reserva sigue en el core. Nadie dispara un segundo cargo ni un segundo envío con otra clave. El contact center ve el estado «en revisión».

Un escenario útil cabe en media página. Si hace falta un libro, el escenario está mezclando diseño interno.

Estos escenarios alimentan la fase B y los requisitos. También sirven en la fase G: un incremento que autentica dentro del canal, o que asienta después de responder «éxito» en la transferencia interna, no cumple el escenario.

### Análisis de brechas

Se listan bloques de la baseline y del target. Lo que está en el target y no en la baseline es un gap. Lo que está en la baseline y no en el target es una pieza a retirar o a dejar fuera de alcance.

<figure class="reducida">
<img src="../diagramas/export/togaf-matriz-gaps.svg" alt="Gaps del canal por dominio">
<figcaption>Figura 5. Gaps por dominio. La diferencia entre baseline y target se reparte en negocio, datos, aplicaciones y tecnología. Fuente editable: <code>diagramas/uml/togaf-matriz-gaps.puml</code>.</figcaption>
</figure>

| Bloque | Baseline | Target | Gap |
| --- | --- | --- | --- |
| Acceso digital unificado | Canales parciales. | Login federado en la app. | Identidad en el canal nuevo. |
| Orden idempotente | No hay orden digital única. | Toda orden lleva clave. | Dato y aplicación de la orden. |
| Transferencia interna digital | Recorrido incompleto. | Asiento síncrono en el core. | Canal y contrato con el core. |
| Pago interbancario digital | Recorrido incompleto. | Aceptar, enviar, reintentar, revisar. | Cola, adaptador y estados. |
| Core on-premise | Existe. | Se conserva. | Fuera de alcance: no es gap. |

«Core on-premise» es una decisión de alcance. Tratarlo como gap empuja una migración que esta vuelta no pidió.

### Hoja de ruta

La hoja de ruta ordena transiciones. Cada una tiene valor, dependencia y criterio de cierre. Nace en la fase E y se convierte en plan en la fase F.

<figure class="reducida">
<img src="../diagramas/export/togaf-hoja-ruta.svg" alt="Hoja de ruta de transiciones del canal">
<figcaption>Figura 6. Hoja de ruta. Cada transición deja un incremento operable. El core sigue siendo el sistema de registro. Fuente editable: <code>diagramas/uml/togaf-hoja-ruta.puml</code>.</figcaption>
</figure>

| Transición | Valor | Dependencia | Cierre |
| --- | --- | --- | --- |
| 1 | El cliente entra y consulta saldo. | Enlace al core e IdP. | Login y saldo informativo en marcha. |
| 2 | El cliente transfiere dentro del banco. | Transición 1 y contrato de asiento. | Transferencia síncrona sin doble cargo. |
| 3 | El cliente paga a otro banco. | Transición 2 y contrato de cámara. | Pago aceptado termina liquidado, rechazado o en revisión. |

Una hoja que solo lista proyectos de infraestructura no dice qué podrá hacer el banco al terminar cada paso.

Cada transición nombra también lo que el cliente todavía no puede hacer. Al cerrar la transición 1, el cliente entra y consulta. Todavía no transfiere. Esa frase evita que una entrega parcial se presente como canal completo.

| Transición | El cliente ya puede | El cliente todavía no puede |
| --- | --- | --- |
| 1 | Entrar y consultar saldo informativo. | Transferir o pagar a otro banco. |
| 2 | Transferir dentro del banco. | Pagar a otro banco. |
| 3 | Completar los cuatro recorridos. | Nada del alcance de esta vuelta. |

### Evaluación de preparación

Antes de abrir la fase A, y otra vez antes del plan, conviene preguntar si el banco puede sostener el cambio.

| Factor | Pregunta | En el caso |
| --- | --- | --- |
| Patrocinio | ¿Retail y el core aceptan el alcance? | Retail pide el canal; el core exige seguir siendo registro. |
| Capacidad | ¿Hay Board, arquitectos y operación? | La preliminar los nombra. |
| Datos | ¿Está claro el dueño de cada dato? | La fase C lo cierra. |
| Tecnología | ¿Existe o puede existir el enlace privado? | Dependencia de la transición 1. |
| Riesgo | ¿Identidad y auditoría están en el alcance? | Sí: token, máscara y rastro. |

Una preparación baja no cancela el ADM. Obliga a recortar alcance o a hacer primero la iteración de capacidad.

### Viewpoints y vistas

Cada fase produce vistas. Un viewpoint de este manual ya se listó en los conceptos núcleo. Aquí importa el uso:

1. Elegir el interesado y la preocupación.
2. Elegir el viewpoint.
3. Construir la vista con artefactos: tabla, matriz o diagrama.
4. Revisar la vista con ese interesado, no con todos a la vez.
5. Guardar la vista en el repositorio, junto al entregable que alimenta.

Una vista de despliegue que también intenta explicar el asiento mezcla dos preocupaciones. Operaciones no ve el fallo. El core no ve el dueño del dato. Dos vistas cortas sirven más que un dibujo total.

## Las fases como sistema

Cada fase del ADM se puede leer como un sistema. Tiene un **ambiente** que no controla, una **frontera** que declara qué entra en esta vuelta, una **entrada**, un **proceso**, un **control** y una **salida**. Esa lectura no sustituye al ADM. Ordena lo que cada fase ya pide: de dónde parte, qué transforma, qué la corrige y qué deja aprobado.

<figure>
<img src="../diagramas/export/togaf-enfoque-sistemas.svg" alt="Enfoque de sistemas de una fase del ADM">
<figcaption>Figura 7. Enfoque de sistemas de una fase. El ambiente aporta y recibe. Dentro de la frontera, la entrada alimenta el proceso. El control corrige el trabajo y la salida se entrega. Fuente editable: <code>diagramas/mermaid/togaf/enfoque-sistemas.mmd</code>.</figcaption>
</figure>

| Componente | Qué nombra en una fase | En Banco Horizonte |
| --- | --- | --- |
| Ambiente | Lo que rodea a la fase y no se rediseña aquí. | Interesados, estrategia, core, IdP, cámara y regulación. |
| Frontera | El recorte de alcance, detalle y horizonte. | Canal de consulta y pagos. El libro no se migra. |
| Entrada | Entregables previos, requisitos y baseline. | Request for Architecture Work, principios, core e IdP actuales. |
| Proceso | Los pasos con los que la fase responde su pregunta. | Describir, contrastar gaps, planear o gobernar, según la fase. |
| Control | Lo que acepta, corrige o rechaza el trabajo. | Principios de dinero, requisitos, Architecture Board y conformidad. |
| Salida | El entregable que la fase siguiente puede usar. | Visión, definición, hoja de ruta, plan, incremento o decisión de cambio. |

La gestión de requisitos atraviesa el control de todas las fases. Un requisito nuevo no se cuela por la salida: vuelve al proceso de la fase que puede resolverlo, o reabre la visión.

Las fases A a H usan la misma ficha: objetivo, entradas, pasos, salida, el ejemplo del Banco Horizonte y el error frecuente. La preliminar usa esa ficha para preparar el marco. El detalle de cada fase, más abajo, llena esa ficha. La tabla siguiente solo muestra cómo encaja cada fase A a H en el sistema.

| Fase | Entrada | Proceso | Control | Salida |
| --- | --- | --- | --- | --- |
| A · Visión | Request for Architecture Work, marco y baseline de alto nivel. | Alcance, interesados, valor, riesgos y aprobación. | Principios, Board y requisitos de la vuelta. | Visión y Statement of Architecture Work. |
| B · Negocio | Visión, escenarios y capacidades actuales. | Baseline, target, gaps e impactos de negocio. | Principios de negocio y dueños de requisitos. | Arquitectura de negocio y gaps de recorridos. |
| C · Datos | Negocio, inventario de datos y reglas de visibilidad. | Dueños, entidades, flujos y gaps de datos. | Core como registro; máscara y rastro. | Catálogo, matriz dato–dueño y gaps de datos. |
| C · Aplicaciones | Negocio, datos, catálogo y contratos. | Baseline, target, relaciones y gaps de aplicaciones. | Reutilizar core, IdP y cámara; no meter el core en el canal. | Catálogo, contratos y gaps de aplicaciones. |
| D · Tecnología | Definición de B y C, estándares y restricciones. | Dónde corre cada aplicación y qué pasa si falla un enlace. | Continuidad, seguridad y enlace al core. | Target de despliegue y gaps de tecnología. |
| E · Oportunidades | Gaps consolidados, visión y restricciones. | Agrupar trabajo en transiciones operables. | Cada transición respeta las reglas de dinero. | Hoja de ruta y paquetes de trabajo. |
| F · Plan | Hoja de ruta, portafolio, costo y riesgo. | Priorizar, alinear y pedir aprobación. | Board: incremento de negocio, no solo fechas. | Plan de migración y encargo para G. |
| G · Gobierno | Plan, definición, contratos y criterios. | Revisar conformidad mientras se construye. | Principios convertidos en rechazo o aceptación. | Incremento aceptado o rechazado; desvíos con caducidad. |
| H · Cambio | Arquitectura en operación, incidentes y requisitos nuevos. | Clasificar el cambio y decidir si reabre el ADM. | Un cambio de principio no cabe en un adaptador. | Registro de cambios y, si hace falta, nueva vuelta. |

La frontera de esta vuelta es la misma en A a H: el canal de consulta y pagos. Cambia la pregunta de cada fase, no el banco que se describe. Si una fase mueve la frontera —por ejemplo, si D decide migrar el libro—, el control debe devolver el trabajo a la visión.

## Fase preliminar

La fase preliminar prepara la capacidad de arquitectura. Describe cómo se va a trabajar. El canal todavía no es el objeto del diseño.

#### Objetivo

Dejar un marco usable: alcance de la práctica, principios, organización, herramientas y repositorio mínimo.

#### Entradas

- Estrategia y restricciones del banco.
- Marcos externos que el banco ya reconoce: TOGAF, BIAN, normas internas.
- Inventario inicial de sistemas: core, IdP, canales actuales.
- Mandato de quien patrocina la práctica de arquitectura.

#### Pasos

1. Delimitar las unidades de empresa que entran: retail digital, core, identidad, pagos.
2. Confirmar el marco: TOGAF adaptado, más las reglas de dinero del banco.
3. Fijar principios con implicación comprobable.
4. Nombrar el Architecture Board y quién aprueba una visión.
5. Decidir el repositorio mínimo y quién lo mantiene.
6. Acordar el vocabulario: canal, core, cámara, orden, asiento, clave.

#### Salida

- Principios aprobados.
- Marco a medida.
- Órgano de gobierno nombrado.
- Repositorio mínimo abierto.
- Condiciones para emitir un Request for Architecture Work.

#### En el ejemplo del Banco Horizonte

El banco ya opera el core. La preliminar declara que el canal nuevo se gobierna con los principios de dinero y que el centro de datos sigue dueño del asiento. El Board incluye arquitectura, riesgo, operaciones y un representante del core. Retail patrocina el canal; no aprueba solo el target.

#### Error frecuente

Tratar la preliminar como un trámite de plantillas. Si el Board no existe, la fase A no tiene quién apruebe la visión. Si los principios no tienen implicación, la fase G no tiene criterio de rechazo.

## Fase A · Visión de arquitectura

La fase A abre el ciclo. Explica por qué se hace el trabajo y qué valor se espera. El **Request for Architecture Work** es la entrada que abre esta fase. El **Statement of Architecture Work** es la salida aprobada.

En el enfoque de sistemas, el ambiente de A son los interesados, la estrategia y la baseline de alto nivel. La frontera es el canal de consulta y pagos. El control son los principios, los requisitos de la vuelta y el Board.

#### Objetivo

Una visión aprobada, con alcance, interesados, riesgos y un Statement of Architecture Work.

#### Entradas

- Request for Architecture Work.
- Principios y marco de la preliminar.
- Impulsores de negocio: canal digital, trazabilidad, menor fricción.
- Baseline de alto nivel: core, IdP, canales actuales.

#### Pasos

1. Montar el proyecto de arquitectura.
2. Identificar interesados y preocupaciones.
3. Confirmar impulsores, metas y restricciones.
4. Evaluar capacidades actuales y la disposición al cambio.
5. Definir alcance, horizonte y detalle.
6. Confirmar principios, incluida la parte de negocio.
7. Redactar la visión, el valor esperado y los indicadores.
8. Identificar riesgos de transformación.
9. Obtener la aprobación del Statement of Architecture Work.

#### Salida

- Visión de arquitectura.
- Mapa de interesados.
- Principios confirmados.
- Riesgos de transformación.
- Statement of Architecture Work aprobado.

#### En el ejemplo del Banco Horizonte

La visión dice: el cliente completa login, saldo, transferencia y pago a otro banco desde la app; el canal corre en AWS; el core sigue contabilizando. El indicador es «un pago aceptado termina liquidado, rechazado o en revisión, sin doble cargo, con rastro de auditoría». El riesgo principal es tratar la nube como sistema de registro.

La visión nombra también lo que no promete: no reduce a cero la latencia del core, no sustituye la cámara y no convierte la caché en fuente de autorización. Esas frases evitan que la fase E herede expectativas que el target no puede cumplir.

#### Error frecuente

Escribir una visión de productos: Fargate, colas, API manager. Esa lista pertenece más adelante. La visión habla de valor, alcance, riesgo y de lo que el banco podrá hacer.

## Fase B · Arquitectura de negocio

La fase B describe el negocio que el target debe sostener.

En el enfoque de sistemas, B recibe la visión y los escenarios. El proceso describe baseline, target y gaps de capacidades. El control impide que una pantalla sustituya a un resultado de negocio. La salida es la arquitectura de negocio que C debe poder sostener.

#### Objetivo

Baseline y target de negocio, gaps y una primera lectura de impactos.

#### Entradas

- Visión y Statement of Architecture Work.
- Capacidades y procesos actuales de retail.
- Escenarios de los cuatro recorridos.
- Principios de negocio.

#### Pasos

1. Reunir el material de referencia y la baseline.
2. Describir baseline y target: capacidades, procesos, organización y escenarios.
3. Analizar gaps de negocio.
4. Resolver impactos sobre el paisaje: sucursal, contact center, riesgo.
5. Actualizar requisitos de negocio.
6. Cerrar la arquitectura de negocio con los interesados.

#### Salida

- Descripción de baseline y target de negocio.
- Gaps de negocio.
- Escenarios actualizados.
- Requisitos de negocio con dueño.

#### En el ejemplo del Banco Horizonte

La baseline de negocio tiene canales actuales, atención en sucursal y un core que ya mueve dinero. El cliente digital, cuando existe, no recorre un canal unificado con las mismas reglas.

El target nombra capacidades, no pantallas. El pago a otro banco cierra cuando la cámara liquida o rechaza. Si los reintentos se agotan, la orden pasa a revisión y la reserva sigue en el core.

| Capacidad | Proceso de negocio | Resultado que cierra el proceso |
| --- | --- | --- |
| Acceso del cliente | Autenticar y abrir sesión. | Sujeto válido en el canal. |
| Consulta de posición | Pedir y mostrar saldo. | Dato visible, marcado según origen. |
| Transferencia interna | Ordenar, validar, asentar. | Débito y crédito en el core. |
| Pago interbancario | Ordenar, reservar, enviar, cerrar. | Liquidado, rechazado o en revisión. |
| Auditoría del recorrido | Dejar rastro de sujeto, orden, clave y asiento. | El rastro explica; el libro prueba. |

Un impacto de paisaje es el contact center: debe poder ver el estado de la orden, incluido «en revisión», sin pedir al canal un saldo oficial distinto del core.

El gap de negocio es la ausencia de recorridos digitales unificados con esas mismas reglas.

#### Error frecuente

Describir el negocio como un inventario de pantallas. La fase B habla de capacidades, procesos y resultados observables. La pantalla es un medio.

## Fase C · Sistemas de información

La fase C cubre datos y aplicaciones. TOGAF permite empezar por cualquiera de los dos. En un banco conviene no perder el dueño del dato. Si las aplicaciones se dibujan primero, el saldo tiende a «aparecer» donde está la pantalla.

### Fase C · Datos

En el enfoque de sistemas, datos recibe el negocio y el inventario actual. El control es el dueño de cada dato: el core sigue siendo el sistema de registro. La salida nombra entidades, flujos y gaps, no pantallas.

#### Objetivo

Baseline y target de datos, con dueños, entidades, flujos y reglas de visibilidad.

#### Entradas

- Arquitectura de negocio y escenarios.
- Inventario de datos del core y del IdP.
- Reglas de enmascarado, rastro y retención.
- Principios de dinero e identidad.

#### Pasos

1. Reunir la baseline de datos: qué existe hoy y quién lo guarda.
2. Describir el target: entidades nuevas, dueños y flujos.
3. Asignar dueño a cada dato del alcance.
4. Analizar gaps de datos.
5. Resolver impactos sobre riesgo, core y canales actuales.
6. Cerrar la arquitectura de datos con los interesados.

#### Salida

- Catálogo de entidades.
- Matriz dato–dueño.
- Flujos de saldo, orden, token y resultado de cámara.
- Gaps de datos.

#### En el ejemplo del Banco Horizonte

La baseline de datos ya tiene saldo y asiento en el core, e identidad en el IdP. Falta una orden digital con clave de idempotencia y un rastro que una sujeto, orden y asiento.

| Dato | Dueño | El canal puede |
| --- | --- | --- |
| Saldo y asiento | Core | Leer el saldo. Pedir reserva y asiento. |
| Orden y clave de idempotencia | Canal | Crear, actualizar estado y repetir la respuesta ya guardada. |
| Token de sesión | IdP | Recibir el sujeto. |
| Resultado de cámara | Cámara, vía adaptador | El canal guarda acuse, liquidación o rechazo junto a la orden. |
| Número de cuenta visible | Canal, proyección | Mostrar y guardar enmascarado. |
| Tope diario | Banco, vía límites | Aplicar el tope vigente. |

La consulta puede copiar el saldo a una caché de vida corta. Esa copia informa. El dueño sigue siendo el core. Un débito pregunta al dueño.

El gap de datos es la orden digital con idempotencia y el rastro. Una tabla nueva en la nube no cierra ese gap si el dueño del saldo sigue ambiguo.

#### Error frecuente

Crear un «saldo del canal» para ir más rápido. Ese dato, si se trata como oficial, abre un segundo libro.

### Fase C · Aplicaciones

En el enfoque de sistemas, aplicaciones recibe negocio y datos. El ambiente incluye core, IdP y cámara. La frontera deja esos sistemas fuera del canal. El control rechaza un target que meta el core dentro del perímetro de la app.

#### Objetivo

Baseline y target de aplicaciones, con servicios, relaciones y contratos.

#### Entradas

- Arquitectura de negocio y de datos.
- Catálogo de sistemas actuales.
- Contratos del core, del IdP y de la cámara.
- Restricciones de reutilización: qué no se reescribe en esta vuelta.

#### Pasos

1. Describir la baseline de aplicaciones.
2. Describir el target: sistemas nuevos, reutilizados y externos.
3. Relacionar cada capacidad con un sistema.
4. Analizar gaps de aplicaciones.
5. Resolver impactos sobre desarrollo, operaciones y el core.
6. Cerrar con los interesados.

#### Salida

- Catálogo de aplicaciones.
- Diagrama de relaciones.
- Contratos de alto nivel con core, IdP y cámara.
- Gaps de aplicaciones.

#### En el ejemplo del Banco Horizonte

La baseline tiene core, IdP y aplicaciones de canal parciales. El target nombra el canal unificado: app, borde, BFF, consulta, transferencias, almacén de órdenes, caché informativa y adaptadores de core y de cámara.

| Aplicación | Papel | En esta vuelta |
| --- | --- | --- |
| App | Experiencia del cliente. | Entra. |
| IdP | Autenticación. | Se reutiliza. |
| Canal | Orquesta recorridos y guarda la orden. | Se construye. |
| Core | Sistema de registro. | Se reutiliza, con contrato. |
| Cámara | Liquidación interbancaria. | Sistema externo, con contrato. |

| Capacidad | Aplicación que la cumple | Relación |
| --- | --- | --- |
| Acceso del cliente | IdP y borde | El canal recibe el sujeto. |
| Consulta de posición | Consulta, caché y core | La caché informa. |
| Transferencia interna | Transferencias y core | El core asienta. |
| Pago interbancario | Transferencias, cola, adaptador y cámara | Aceptar, enviar, reintentar. |

El gap de aplicaciones es el canal y sus adaptadores. Reescribir el core en esta vuelta cambiaría el alcance.

#### Error frecuente

Meter el core dentro del perímetro del canal. El diagrama parece más simple y el banco pierde el sistema de registro.

## Fase D · Arquitectura de tecnología

La fase D dice dónde corre cada aplicación y con qué plataformas.

En el enfoque de sistemas, D recibe la definición de B y C. El proceso coloca cada aplicación y nombra el fallo de zona o de enlace. El control es la continuidad del core: la caché informa y no autoriza un débito. Mover el libro a la nube cruzaría la frontera de esta vuelta.

#### Objetivo

Baseline y target de tecnología, gaps e impactos.

#### Entradas

- Arquitecturas de negocio, datos y aplicaciones.
- Estándares de plataforma del banco.
- Restricciones de red, seguridad y continuidad.

#### Pasos

1. Describir la baseline de tecnología: centro de datos, enlaces, canales actuales.
2. Describir el target: borde, región, zonas, enlace privado, secretos, observabilidad.
3. Analizar gaps de tecnología.
4. Resolver impactos: operación, seguridad, continuidad del core.
5. Cerrar con infraestructura y seguridad.

#### Salida

- Descripción de baseline y target de tecnología.
- Gaps de tecnología.
- Requisitos no funcionales con dueño: disponibilidad, rastro, enlace.

#### En el ejemplo del Banco Horizonte

La baseline de tecnología ya tiene centro de datos, IdP y core. El canal nuevo no parte de una sala vacía.

El target coloca el canal en AWS, en dos zonas, detrás de un borde que termina TLS e inspecciona la petición. El saldo, la reserva y el asiento viajan por enlace privado al centro de datos. Direct Connect es el camino principal; una VPN sitio a sitio es el respaldo. El IdP y el core siguen on-premise.

| Pieza | Dónde corre | Nota |
| --- | --- | --- |
| App | Teléfono del cliente. | Habla solo con la API publicada. |
| Borde y API | AWS. | Valida el token antes de llegar al canal. |
| Servicios del canal | AWS, dos zonas. | Sin secretos en la imagen. |
| Caché de saldo | AWS. | Informa. No autoriza un débito. |
| Core, libro e IdP | Centro de datos. | Siguen siendo sistemas del banco. |

| Fallo | Qué sigue en pie | Qué no se improvisa |
| --- | --- | --- |
| Cae una zona de AWS | La otra zona atiende el canal. | Un asiento local «mientras tanto». |
| Cae Direct Connect | Entra la VPN de respaldo. | Autorizar débitos con la caché. |
| Cae el core | El canal informa indisponibilidad. | Inventar un saldo oficial. |
| Se agotan reintentos a la cámara | La orden pasa a revisión. | Un segundo envío con otra clave. |

El gap de tecnología es el camino público controlado, el camino privado al core y la operación de las colas del pago interbancario. Mover el libro a la nube queda fuera de esta vuelta. Un inventario de cuentas de nube no cierra ese gap si el enlace al core sigue sin dueño.

#### Error frecuente

Convertir la fase D en un catálogo de servicios de nube. La pregunta es dónde corre cada aplicación del target y qué pasa cuando un enlace o una zona fallan.

## Fase E · Oportunidades y soluciones

La fase E junta los gaps de B, C y D y los convierte en paquetes de trabajo.

En el enfoque de sistemas, la entrada de E son los gaps consolidados. El proceso agrupa trabajo en transiciones. El control exige que cada transición deje un incremento operable y respete las reglas de dinero. La salida es la hoja de ruta, todavía no el plan aprobado.

#### Objetivo

Una primera hoja de ruta: incrementos, dependencias y un enfoque de transición.

#### Entradas

- Gaps consolidados de los cuatro dominios.
- Restricciones de implementación: el core se reutiliza, el enlace hay que construirlo, la cámara es externa.
- Visión y requisitos.

#### Pasos

1. Confirmar atributos de cambio y restricciones.
2. Consolidar gaps.
3. Agrupar trabajo en paquetes y transiciones.
4. Confirmar que cada transición deja un incremento operable.
5. Actualizar la visión y los requisitos si el recorte cambió.

#### Salida

- Hoja de ruta inicial.
- Paquetes de trabajo.
- Transiciones con criterio de cierre.

#### En el ejemplo del Banco Horizonte

Tres transiciones bastan. El detalle de valor, dependencia y cierre está en la técnica de hoja de ruta.

| Transición | Incremento operable |
| --- | --- |
| 1 | Identidad federada y consulta de saldo. |
| 2 | Transferencia interna síncrona, con asiento en el core. |
| 3 | Pago interbancario asíncrono, con reintentos y revisión. |

Cada transición respeta las reglas de dinero. El pago a otro banco espera a que la transferencia interna ya asiente en el core y no use la caché para autorizar un débito.

#### Error frecuente

Agrupar por equipos o por productos, sin incremento operable. «Terminar AWS» no dice qué podrá hacer el cliente.

## Fase F · Plan de migración

La fase F convierte esa hoja de ruta en un plan: prioridad, costo, riesgo y dependencia con el portafolio.

En el enfoque de sistemas, F recibe la hoja de ruta y el portafolio del banco. El ambiente incluye otros trabajos, costo y operación. El control es el Board: un plan que solo lista fechas de infraestructura no sale aprobado.

#### Objetivo

Un plan de migración aprobado, alineado con el resto del banco.

#### Entradas

- Hoja de ruta de la fase E.
- Portafolio de proyectos del banco.
- Estimaciones de costo, riesgo y dependencia.
- Criterios de gobierno.

#### Pasos

1. Confirmar prioridad de cada transición.
2. Nombrar dependencias: enlace al core, contratos de cámara, capacidad de operaciones.
3. Estimar costo y riesgo a nivel de plan.
4. Alinear el plan con otros trabajos del banco.
5. Obtener la aprobación del Architecture Board.

#### Salida

- Plan de migración aprobado.
- Dependencias y riesgos del plan.
- Encargo de implementación para la fase G.

#### En el ejemplo del Banco Horizonte

El plan ordena las tres transiciones, nombra el enlace al core como dependencia de la primera, y deja el plan de recuperación del core en el centro de datos. Publicar el canal no incluye un corte del libro. Desarrollo trata el target como compromiso de entrega solo después de esa aprobación.

#### Error frecuente

Aprobar un plan que solo lista fechas de infraestructura. El Board necesita ver el incremento de negocio de cada transición y el riesgo de dinero.

## Fase G · Gobierno de implementación

La fase G acompaña la construcción. La arquitectura sigue viva cuando se aprueba el plan.

En el enfoque de sistemas, G recibe el plan y los contratos. El proceso revisa conformidad mientras se construye. El control convierte cada principio en un criterio de aceptación o de rechazo. La salida es un incremento aceptado, o un desvío con dueño y caducidad.

#### Objetivo

Que lo que se implementa cumpla el target y los contratos de arquitectura.

#### Entradas

- Plan de migración.
- Definición de arquitectura.
- Contratos propuestos con quien construye.
- Criterios de conformidad.

#### Pasos

1. Confirmar alcance y prioridad de cada despliegue.
2. Firmar contratos de arquitectura.
3. Revisar conformidad durante el desarrollo.
4. Aceptar o rechazar el incremento.
5. Cerrar la revisión de implementación y actualizar el repositorio.

#### Salida

- Contratos firmados.
- Informes de conformidad.
- Incrementos aceptados o rechazados.
- Desvíos aceptados, con dueño y caducidad.

#### En el ejemplo del Banco Horizonte

Un contrato de la transición 2 dice: la transferencia espera el asiento del core; un reintento reusa la clave; el canal no escribe el libro. Si una entrega guarda un saldo oficial en la nube, la fase G la rechaza aunque las pruebas de pantalla pasen. Volver a la imagen anterior del canal no revierte un asiento.

#### Error frecuente

Tratar la fase G como una firma al final. La conformidad se revisa mientras se construye. Un rechazo tardío llega cuando el desvío ya es baseline de hecho.

## Fase H · Gestión del cambio

La fase H vigila el target ya en marcha. El mundo cambia: un riel nuevo, un tope regulatorio, un core que expone otra API.

En el enfoque de sistemas, el ambiente de H es la operación real: incidentes, cámara, core e IdP. El proceso clasifica el cambio. El control distingue un ajuste de adaptador de un cambio de principio. Si el principio cambió, la salida reabre el ADM.

#### Objetivo

Detectar cambios, decidir si hace falta una nueva vuelta del ADM y mantener el valor de la arquitectura.

#### Entradas

- Arquitectura en operación.
- Requisitos nuevos o cambiados.
- Incidentes, desvíos y caducidad de excepciones.
- Cambios de sistemas relacionados: core, IdP, cámara.

#### Pasos

1. Registrar el cambio y su origen.
2. Clasificarlo: ajuste, nueva transición o nuevo ciclo.
3. Evaluar impacto sobre principios, datos y contratos.
4. Decidir con el Board.
5. Actualizar el repositorio y, si hace falta, reabrir el ADM.

#### Salida

- Registro de cambios.
- Decisión de gobierno.
- Encargo de nueva vuelta, cuando corresponda.

#### En el ejemplo del Banco Horizonte

Si la cámara cambia el contrato de acuse, el cambio puede resolverse en el adaptador, con gobierno. Si el banco decide que el canal pase a ser sistema de registro, el cambio contradice un principio y exige una nueva visión.

#### Error frecuente

Tratar todo cambio como mantenimiento menor. Un cambio de principio no cabe en el adaptador.

## Contenido de arquitectura

TOGAF distingue tres clases de contenido.

| Clase | Qué es | Ejemplo en el caso |
| --- | --- | --- |
| Entregable | Producto contractual de una fase, sujeto a revisión. | Visión, definición de arquitectura, plan de migración. |
| Artefacto | Pieza que describe un aspecto: catálogo, matriz, diagrama. | Catálogo de aplicaciones, matriz dato–dueño, despliegue. |
| Building block | Pieza de capacidad o de solución, reutilizable. | Reserva de fondos; adaptador de core. |

<figure class="reducida">
<img src="../diagramas/export/togaf-entregables.svg" alt="Flujo de entregables del ADM">
<figcaption>Figura 8. Entregables. Cada producto alimenta al siguiente. Fuente editable: <code>diagramas/uml/togaf-entregables.puml</code>.</figcaption>
</figure>

### Catálogo de entregables

| Fase | Entregable | Quién lo usa |
| --- | --- | --- |
| Preliminar | Marco, principios, Board. | Toda la práctica. |
| A | Visión y Statement of Architecture Work. | Board, retail, arquitectura. |
| B a D | Definición de arquitectura. | Board, desarrollo, operaciones, core. |
| E | Hoja de ruta. | Portafolio y Board. |
| F | Plan de migración. | Board y quien construye. |
| G | Contratos e informes de conformidad. | Desarrollo, Board, operaciones. |
| H | Registro de cambios. | Board y dueños de requisito. |

### Catálogo de artefactos

| Artefacto | Dominio | Pregunta que responde |
| --- | --- | --- |
| Mapa de interesados | Todos | Quién necesita qué. |
| Catálogo de capacidades | Negocio | Qué debe poder hacer el banco. |
| Escenarios | Negocio | Qué resultado es observable. |
| Matriz dato–dueño | Datos | Quién manda sobre cada dato. |
| Catálogo de aplicaciones | Aplicaciones | Qué sistema cumple cada capacidad. |
| Diagrama de despliegue | Tecnología | Dónde corre cada pieza. |
| Matriz de gaps | Todos | Qué falta entre baseline y target. |
| Contrato de arquitectura | Gobierno | Qué se aceptará en la fase G. |

Un artefacto sin pregunta es un dibujo. Un entregable sin artefactos es un relato que nadie puede contrastar.

### Building blocks del caso

| ABB | SBB de esta vuelta |
| --- | --- |
| Autenticar al cliente | IdP del banco y validación del token en el borde. |
| Consultar posición | Servicio de consulta, caché informativa y lectura al core. |
| Registrar la orden | Servicio de transferencias y almacén de órdenes. |
| Reservar y asentar | Adaptador de core por enlace privado. |
| Ejecutar pago interbancario | Outbox, cola y adaptador de cámara. |
| Dejar rastro | Registro de auditoría con correlación, clave y asiento. |

Si mañana cambia el producto de borde, el ABB «autenticar al cliente» permanece. El SBB se sustituye y el contrato se actualiza.

### Piezas de ejemplo

**Catálogo de capacidades, fragmento.**

| Capacidad | Resultado | Dueño de negocio |
| --- | --- | --- |
| Acceso del cliente | Sujeto autenticado en el canal. | Retail, con riesgo. |
| Consulta de posición | Saldo visible, marcado según origen. | Retail. |
| Transferencia interna | Asiento de débito y crédito. | Retail, con core. |
| Pago interbancario | Liquidado, rechazado o en revisión. | Retail, con pagos. |

**Matriz aplicación–dato, fragmento.**

| Aplicación | Lee | Escribe |
| --- | --- | --- |
| Consulta | Saldo del core o de la caché. | Nada oficial. |
| Transferencias | Límites, estado de la orden. | Orden, clave, pendiente. |
| Core | Cuentas y asientos. | Reserva, débito, crédito, liberación. |
| Adaptador de cámara | Pendiente de envío. | Nada en el libro. Devuelve acuse, liquidación o rechazo al canal. |

Estas piezas no sustituyen la definición de arquitectura. La hacen revisable. Un Board que solo recibe prosa no puede señalar el dato sin dueño.

## Repositorio y continuum

El repositorio guarda lo que la práctica necesita reutilizar. El continuum ordena esos activos desde lo más genérico hasta lo propio del banco.

<figure class="reducida">
<img src="../diagramas/export/togaf-repositorio.svg" alt="Repositorio y continuum">
<figcaption>Figura 9. Repositorio y continuum. La primera vuelta toma prestado de fuera. Las siguientes reutilizan lo ya aprobado. Fuente editable: <code>diagramas/uml/togaf-repositorio.puml</code>.</figcaption>
</figure>

Un repositorio mínimo para esta vuelta guarda:

1. Principios aprobados.
2. Mapa de interesados.
3. Baseline y target de los cuatro dominios.
4. Gaps y hoja de ruta.
5. Contratos de arquitectura de cada transición.
6. Registro de decisiones y de desvíos aceptados.
7. Registro de cambios de la fase H.

No hace falta una herramienta concreta. Hace falta que la siguiente vuelta encuentre esas piezas. Un repositorio que solo guarda diagramas exportados pierde principios, contratos y desvíos.

### Qué entra del continuum externo

| Activo externo | Uso en el caso |
| --- | --- |
| TOGAF | Método, vocabulario y gobierno. |
| BIAN | Nombres de capacidad: cuenta, orden de pago, ejecución. |
| Normas internas del banco | Identidad, rastro, enlace, continuidad. |

El continuum externo no sustituye la baseline del banco. BIAN ayuda a nombrar. El core real del banco dice qué contrato existe hoy.

### Piezas mínimas del repositorio

| Pieza | Ejemplo guardado al cerrar esta vuelta |
| --- | --- |
| Principio | «El core es el sistema de registro», con implicación. |
| Interesado | Operaciones: preocupación del enlace al core. |
| Baseline | Core, IdP y canales actuales. |
| Target | Canal unificado en AWS, core intacto. |
| Gap | Orden idempotente; enlace privado; pago con reintentos. |
| Contrato | Transición 2: transferencia síncrona. |
| Decisión | La caché informa y no autoriza un débito. |
| Desvío | Retraso de un minuto en el contact center, con caducidad. |
| Cambio | Nuevo tope diario, clasificado como ajuste. |

La siguiente vuelta empieza por estas piezas. Si solo encuentra SVG exportados, vuelve a discutir el dueño del saldo.

## Capacidad y gobierno

La arquitectura de empresa es una capacidad. TOGAF pide roles, un órgano de gobierno y un modo de comprobar conformidad.

### Roles

| Rol | Qué hace | Qué no hace |
| --- | --- | --- |
| Patrocinador | Da mandato y desbloquea alcance. | Diseñar el canal. |
| Architecture Board | Aprueba visión, plan y desvíos. | Escribir el servicio de transferencias. |
| Arquitecto de empresa | Cuida paisaje, principios y repositorio. | Sustituir al dueño del core. |
| Arquitecto de solución | Baja el target al canal. | Cambiar un principio por su cuenta. |
| Desarrollo | Construye según contrato. | Aceptar su propio desvío. |
| Operaciones y seguridad | Opera y vigila conformidad de plataforma. | Redefinir el dueño del saldo. |

### Architecture Board

En Banco Horizonte, el Board aprueba la visión, el plan y los desvíos. Comprueba que el diseño respeta principios y contratos. Se reúne con un orden del día corto: decisión pedida, principio afectado, riesgo de dinero, recomendación.

El gobierno se nota en tres momentos:

1. **Antes de construir.** Statement of Architecture Work y plan aprobados.
2. **Durante la construcción.** Fase G y contratos.
3. **Después de operar.** Fase H y requisitos nuevos.

### Sesión de ejemplo del Board

Orden del día de la aprobación del plan:

1. Recordar alcance y principios.
2. Revisar las tres transiciones y el incremento de cada una.
3. Confirmar la dependencia del enlace al core.
4. Escuchar el riesgo de dinero: doble cargo, segundo libro, reserva huérfana.
5. Decidir: aprobar, aprobar con condiciones, o devolver a la fase E.

Una sesión que solo presenta diapositivas de nube no da al Board materia para decidir. La materia es el incremento de negocio, el gap que cierra y el principio que protege.

### Criterios para reabrir el ciclo

| Señal | Respuesta |
| --- | --- |
| Cambia un requisito dentro del target | Gestión de requisitos y, si hace falta, una transición. |
| Cambia un contrato de un sistema relacionado | Fase H y actualización del adaptador o del contrato. |
| Cambia un principio | Nueva visión. El ciclo se reabre desde la fase A. |
| Caduca un desvío y el desvío sigue vivo | Fase G o H: se corrige o se vuelve a aceptar, con nueva fecha. |
| Aparece un segundo libro de hecho | Rechazo de conformidad y, si ya está en producción, cambio urgente. |

### Contratos y desvíos

Un contrato de arquitectura nombra el incremento, los principios que aplican, los criterios de aceptación y lo que queda fuera. Un desvío puede aceptarse, con dueño y fecha de caducidad. Un desvío callado —por ejemplo, un saldo oficial en caché— se convierte en baseline falsa.

| Campo del contrato | Ejemplo, transición 2 |
| --- | --- |
| Incremento | Transferencia interna síncrona. |
| Principios | Core como registro; idempotencia; identidad en el IdP. |
| Aceptación | El core asienta; un reintento no duplica; la cuenta va enmascarada. |
| Fuera de alcance | Pago interbancario; migración del libro. |
| Rechazo | Saldo oficial en el canal; débito autorizado por caché. |

## Un ciclo completo

Esta sección recorre una vuelta del ADM con entregables de ejemplo. No repite las tablas de las fases. Añade fragmentos que un Board podría leer.

### Preliminar y encargo

El Board ya existe. Retail emite el Request for Architecture Work.

**Fragmento del pedido.** «Describir y gobernar el canal de consulta y pagos. Reutilizar core e IdP. Dejar fuera la migración del libro y el rediseño de la cámara.»

### Fase A · Visión y Statement of Architecture Work

El cliente se autentica, consulta, transfiere y paga a otro banco. El valor es operar esos recorridos sin mover el libro y sin doble cargo.

**Fragmento de la visión.** Alcance: cuatro recorridos. Horizonte: tres transiciones. Indicador: un pago aceptado termina liquidado, rechazado o en revisión, con rastro. Fuera de alcance: core, libro, IdP y cámara como sistemas a reescribir.

| Campo del Statement of Architecture Work | Texto de ejemplo |
| --- | --- |
| Pedido | Canal de consulta y pagos. |
| Alcance | Login, saldo, transferencia interna, pago interbancario. |
| Fuera de alcance | Migración del libro; rediseño de IdP, core y cámara. |
| Horizonte | Tres transiciones. |
| Detalle | Solución: capacidades, dueños, aplicaciones, despliegue. |
| Activos | Core, IdP, reglas de dinero, guía de banca. |
| Entregables | Visión, definición, hoja de ruta, plan, contratos. |
| Gobierno | Architecture Board. |
| Aceptación del encargo | Retail patrocina. El core acepta seguir como registro. |

### Fases B a D · Definición

Negocio cierra capacidades y escenarios. Datos asigna dueños. Aplicaciones nombra el canal y deja core, IdP y cámara como sistemas existentes o externos. Tecnología coloca AWS, el borde y el enlace privado.

**Definición de arquitectura, índice de ejemplo.**

1. Alcance y principios confirmados.
2. Baseline y target de negocio, con escenarios.
3. Baseline y target de datos, con dueños.
4. Baseline y target de aplicaciones, con contratos.
5. Baseline y target de tecnología, con fallo de zona y de enlace.
6. Gaps consolidados.
7. Requisitos abiertos y riesgos.

Ese índice es didáctico. El banco puede cambiar los títulos. Omitir dueños, gaps o el sistema de registro deja de ser una definición.

**Riesgos de transformación, fragmento.**

| Riesgo | Efecto | Mitigación en el target |
| --- | --- | --- |
| Tratar la nube como registro | Segundo libro. | Principio y rechazo en fase G. |
| Enlace al core inestable | Consulta y débito degradados. | Camino principal y respaldo; el débito no usa caché. |
| Reintento sin la misma clave | Doble cargo. | Idempotencia en orden y adaptadores. |
| Reserva huérfana | Fondos inmovilizados. | Liberar si la cámara rechaza; revisión si se agotan reintentos. |
| Token aceptado sin validar vigencia | Sesión indebida. | Validación en el borde. |

### Fases E y F · Gaps y plan

Los gaps se agrupan en las tres transiciones. El plan pone el enlace al core como dependencia de la consulta de saldo. El pago interbancario no entra en la primera transición.

| Gap | Transición | Criterio de cierre |
| --- | --- | --- |
| Identidad federada y saldo | 1 | Login y consulta en marcha. |
| Transferencia con asiento | 2 | Débito y crédito en el core, sin doble cargo. |
| Pago con reintentos | 3 | Liquidado, rechazado o en revisión, con reserva intacta. |

### Fase G · Construcción y conformidad

Cada transición tiene contrato. La fase G revisa: token validado en el borde; débito contra el core; outbox y orden escritos juntos; reintento con la misma clave; cuenta enmascarada.

**Ejemplo de rechazo.** Una entrega de la transición 2 autoriza el débito con el saldo en caché «para no esperar al core». El Board rechaza. El principio de dinero pesa más que la latencia.

**Ejemplo de desvío aceptado.** Durante dos semanas, el contact center ve el estado de la orden con un retraso de un minuto. Dueño: operaciones. Caducidad: fecha escrita. El asiento sigue en el core.

**Contrato de la transición 3, fragmento.**

| Campo | Texto |
| --- | --- |
| Incremento | Pago interbancario asíncrono. |
| Aceptación | Orden y pendiente escritos juntos; reintento con la misma clave; reserva liberada si la cámara rechaza; revisión si se agotan los reintentos. |
| Rechazo | Segundo cargo; reserva huérfana; envío sin pendiente durable. |
| Fuera de alcance | Rediseño de la cámara; migración del libro. |

**Revisión de conformidad, extracto.**

| Criterio | Resultado |
| --- | --- |
| Token validado en el borde | Cumple. |
| Débito contra el core, no contra la caché | Cumple. |
| Cuenta enmascarada | Cumple. |
| Outbox y orden en la misma transacción local | Cumple. |
| Reintento con la misma clave | No cumple en el primer candidato. Se rechaza y se corrige. |

### Fase H · Cambio

Con el canal en marcha, un cambio de tope diario actualiza un requisito y el servicio de límites. Un cambio de principio —quién escribe el asiento— reabre el ciclo.

| Cambio | Clasificación | Respuesta |
| --- | --- | --- |
| Nuevo tope diario | Ajuste de requisito | Fase H y servicio de límites. |
| Nuevo código de acuse de la cámara | Ajuste de adaptador | Contrato actualizado, sin nueva visión. |
| El canal pasa a escribir el libro | Cambio de principio | Nueva vuelta del ADM. |

**Registro de cambio, fragmento.** Origen: pagos. Hecho: la cámara añade un código de acuse. Impacto: adaptador y estados de la orden. Principios: intactos. Decisión: ajuste en fase H, contrato actualizado, sin nueva visión.

Si el mismo registro dijera «el canal contabiliza cuando la cámara no responde», el Board reabriría la fase A. El hecho técnico sería el mismo tipo de ticket. El principio afectado no.

El resultado de la vuelta es un canal operable, un repositorio actualizado y un gobierno que puede decir qué se aceptó y qué se desvió.

## Relación con 4+1 y con la guía de banca

Las tres guías hablan del mismo banco. Cada una enseña un método distinto.

| Guía | Método | Qué enseña |
| --- | --- | --- |
| Banca digital | Arquitectura de solución | La solución completa, prácticas y diagramas. |
| 4+1 | Vistas de Kruchten | Qué recorte lee cada interesado. |
| TOGAF | ADM y capacidad de empresa | Cómo se desarrolla, se gobierna y se cambia esa arquitectura. |

4+1 responde «qué vista dibujo». TOGAF responde «en qué fase estoy, qué entregable cierro y quién aprueba». La vista física de 4+1 alimenta el dominio de tecnología. Los escenarios de 4+1 alimentan la fase B y los requisitos. El diagrama de componentes de la guía de banca alimenta el dominio de aplicaciones. Ninguno de esos dibujos, solo, cierra el ADM.

| Pregunta | 4+1 | TOGAF |
| --- | --- | --- |
| Qué ve el analista | Vista lógica. | Fase B y dominio de negocio. |
| Dónde corre | Vista física. | Fase D. |
| Quién aprueba el target | Fuera del modelo. | Board, fases A y F. |
| Qué pasa si cambia el core | Hay que redibujar vistas. | Fase H y, si hace falta, nueva vuelta. |

Un recorrido práctico usa las tres guías en este orden: TOGAF para alcance, principios y gobierno; la guía de banca para la solución; 4+1 para explicar esa solución a cada interesado. Invertir el orden produce diagramas sin dueño de dato ni criterio de rechazo.

## Antipatrones

| Antipatrón | Qué provoca | Corrección |
| --- | --- | --- |
| Copiar el ADM como cascada rígida | Cada fase espera un documento perfecto. | Iterar y declarar alcance, detalle y horizonte. |
| Empezar por la nube | El target se vuelve una lista de productos. | Abrir por visión, negocio y dueño del dato. |
| Un segundo libro en el canal | El saldo oficial se duplica. | Dejar el asiento en el core y gobernarlo en la fase G. |
| Requisitos solo al inicio | Un cambio tardío rompe el target en silencio. | Dejar la gestión de requisitos en el centro. |
| Fase G como trámite | Se acepta una entrega que viola un principio. | Contratos con criterio de rechazo. |
| Repositorio vacío | La siguiente vuelta empieza de cero. | Guardar principios, gaps, contratos y decisiones. |
| Gobierno sin Architecture Board | Nadie puede aceptar un desvío. | Nombrar quién aprueba visión, plan y desvío. |
| Alcance implícito | El canal ignora IdP, core o cámara. | Escribir qué entra y qué queda fuera. |
| Visión de productos | El Board aprueba marcas, no valor. | Hablar de recorridos, indicadores y riesgos. |
| Gap igual a producto | Se compra antes de nombrar la capacidad. | Cerrar el gap; después elegir el SBB. |
| Desvío sin caducidad | La excepción se vuelve baseline. | Dueño, fecha y revisión en la fase H. |
| Técnicas después de las fases | Cada fase inventa su propio método. | Acordar principios, escenarios y gaps antes de B a F. |

## Checklist

- [ ] Alcance, detalle, horizonte y activos reutilizados, escritos.
- [ ] Principios con motivo e implicación comprobable.
- [ ] Interesados, preocupaciones y vistas nombrados.
- [ ] Baseline, target y gap de los cuatro dominios.
- [ ] Dueño de cada dato del alcance.
- [ ] Recorte de identidad, máscara y rastro, cruzado en los dominios.
- [ ] Request for Architecture Work recibido y Statement of Architecture Work aprobado.
- [ ] Iteración declarada: capacidad, arquitectura, transición o gobierno.
- [ ] Hoja de ruta con transiciones operables.
- [ ] Plan de migración con dependencias y riesgos.
- [ ] Contratos de arquitectura para la fase G.
- [ ] Criterio de rechazo escrito.
- [ ] Criterio para reabrir el ciclo en la fase H.
- [ ] Repositorio mínimo actualizado al cerrar la vuelta.
- [ ] El sistema de registro queda identificado.
- [ ] Las reglas de dinero del caso se respetan en cada transición.
- [ ] Cada requisito tiene dueño y fase que lo resuelve.
- [ ] Cada vista responde a un interesado y a un viewpoint.
- [ ] Cada fase A a H nombra entrada, proceso, control, salida y frontera.
- [ ] La ficha de cada fase cierra con el ejemplo del Banco Horizonte y el error frecuente.
- [ ] El Board tiene criterios para aprobar, devolver o reabrir el ciclo.
- [ ] Los desvíos tienen dueño y caducidad.
- [ ] El repositorio guarda decisiones, no solo diagramas.
- [ ] El pago interbancario nombra cola, reintentos, revisión y reserva intacta.

## Glosario

| Término | En este documento |
| --- | --- |
| TOGAF | Marco de arquitectura de empresa de The Open Group. |
| ADM | Método cíclico para desarrollar y gobernar esa arquitectura. |
| BDAT | Dominios de negocio, datos, aplicaciones y tecnología. |
| Paisaje | Conjunto de arquitecturas reconocidas por el banco en un momento. |
| Segmento | Recorte del paisaje. Aquí, el canal de consulta y pagos. |
| Capacidad | Lo que el banco debe poder hacer, con independencia del sistema actual. |
| Baseline | Arquitectura de partida. |
| Target | Arquitectura de llegada del alcance. |
| Gap | Diferencia entre baseline y target. |
| ABB | Building block de arquitectura: la capacidad, independiente del producto. |
| SBB | Building block de solución: la pieza concreta que se implementa. |
| Viewpoint | Convención para construir una vista. |
| Vista | Recorte de la arquitectura para una preocupación. |
| Entregable | Producto contractual de una fase. |
| Artefacto | Catálogo, matriz o diagrama que alimenta un entregable. |
| Interesado | Quien tiene una preocupación sobre la arquitectura. |
| Architecture Board | Órgano que aprueba visión, plan y desvíos. |
| Request for Architecture Work | Pedido que abre la fase A. |
| Statement of Architecture Work | Encargo aprobado que cierra la fase A. |
| Iteración | Vuelta acotada del ADM: capacidad, arquitectura, transición o gobierno. |
| Transición | Incremento operable entre baseline y target. |
| Continuum | Espectro de activos, de lo genérico a lo propio. |
| Repositorio | Lugar donde viven principios, descripciones, bloques y gobierno. |
| Contrato de arquitectura | Acuerdo de conformidad para un incremento. |
| Desvío | Excepción aceptada, con dueño y caducidad. |
| Sistema de registro | Sistema dueño del dato. Aquí, el core para el saldo y el asiento. |
| Canal | Sistema que atiende al cliente. Guarda la orden; el asiento queda en el core. |
| Idempotencia | Repetir la misma clave no duplica el efecto. |
| Fundamental Content | Núcleo de TOGAF 10: conceptos, ADM, técnicas, contenido y gobierno. |
| Series Guides | Guías que configuran el núcleo para un contexto. |
| Conformidad | Grado en que un incremento respeta target, principios y contrato. |
| Portafolio | Conjunto de trabajos del banco con el que se alinea el plan. |
| Outbox | Pendiente durable que permite enviar a la cámara sin perder la orden. |
| Revisión | Estado de la orden cuando se agotan los reintentos a la cámara. La reserva sigue en el core. |
| Segundo libro | Saldo o asiento oficial fuera del sistema de registro. |
| Ambiente | Lo que rodea a una fase y no se rediseña en esa vuelta. |
| Frontera | Recorte de alcance, detalle y horizonte de la fase. |
| Control | Principios, requisitos, Board y conformidad que aceptan o corrigen la salida. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

```bash
bash scripts/build-togaf-pdf.sh
```

El script regenera los SVG de PlantUML y de Mermaid, y luego `docs/togaf.pdf`.

:::
