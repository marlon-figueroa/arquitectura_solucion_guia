---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Arquitectura · BIAN</p>
<p class="portada-titulo">Manual BIAN<br>paisaje de servicios<br>e implementación</p>
<p class="portada-caso">Caso didáctico · Banco Horizonte</p>
<div class="portada-capas">
<p><span>Paisaje</span>Capacidades del banco</p>
<p><span>Dominios</span>Un dueño por hecho</p>
<p><span>Escenarios</span>Recorridos del canal</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Manual didáctico de BIAN Service Landscape 14.0: conceptos núcleo, paisaje de servicios, service domains del canal de banca digital y un recorte completo aplicado a Banco Horizonte.</p>
<ul class="portada-lista">
<li>Fundamentos, el caso, el paisaje y las capas</li>
<li>Fichas de service domains, escenarios y dueños del dato</li>
<li>Un recorte completo con Banco Horizonte</li>
</ul>
<p class="portada-nota">Documento didáctico. BIAN es marca de BIAN Association. Este texto no reproduce el estándar ni sustituye el repositorio oficial. Banco Horizonte no es una institución real.</p>
</div>
</section>

# Manual BIAN: paisaje de servicios e implementación

**BIAN** es un marco de arquitectura de referencia para la industria bancaria. Ofrece un vocabulario común para nombrar capacidades, un paisaje donde esas capacidades se agrupan, y una forma de describir cómo colaboran cuando un cliente recorre el banco. La versión de referencia de este manual es **BIAN Service Landscape 14.0**, publicada en febrero de 2026.

Este manual enseña a usar ese marco. El hilo conductor es **Banco Horizonte**, el mismo banco ficticio de la guía de arquitectura de solución: el cliente inicia sesión, consulta el saldo, transfiere dentro del banco y paga a otro banco. El canal vive en AWS. El core y el libro mayor siguen en el centro de datos y son el sistema de registro.

El texto es original. Cita BIAN como marco de referencia, igual que la guía de banca y el manual TOGAF. No copia capítulos, tablas, diagramas ni el catálogo oficial. Quien necesite el repositorio, las definiciones completas o el material de membresía debe acudir a BIAN Association.

El objetivo es que un equipo pueda nombrar cada capacidad del canal, asignarle un dueño y dejar rastro de qué sistema guarda cada hecho.

## Cómo usar este manual

Orden recomendado:

1. Qué es BIAN 14 y dónde se sitúa frente a la arquitectura de solución.
2. El caso Banco Horizonte, con actores, recorridos y reglas de dinero.
3. Conceptos núcleo: service domain, control record, operación y escenario.
4. El paisaje de servicios, el modelo de capacidades y las capas.
5. La correspondencia entre los nombres de la guía de banca y el paisaje 14.0.
6. Las fichas de los service domains del recorte.
7. Los cuatro recorridos como escenarios, con dueño de cada dato.
8. El mapeo a sistemas reales: canal, core, IdP y cámara.
9. Relación con TOGAF, 4+1 y la guía de banca.
10. Un recorte completo del canal, antipatrones, checklist y glosario.

Cada ficha responde una pregunta. Un service domain que intenta gobernar dos hechos a la vez suele mezclar la orden, el asiento y la pantalla.

Conviene leer el manual en ese orden la primera vez. Después, cada ficha puede consultarse sola: responsabilidad, control record, operaciones, colaboración, el ejemplo del Banco Horizonte y el error frecuente.

## Qué es BIAN 14

BIAN Service Landscape 14.0 organiza el conocimiento de referencia del banco. El paisaje agrupa service domains. Cada service domain nombra una capacidad de negocio con una responsabilidad acotada. Los escenarios muestran cómo esas capacidades colaboran. El modelo de objetos y los control records describen los hechos que cada dominio gobierna.

La versión 14.0 se centra en racionalizar definiciones. Reduce operaciones que no aportaban distinción, añade vínculos con ISO 20022 y reordena varios service domains del área de pagos. También incorpora wireframes nuevos y material pensado para escenarios de pago, seguro y composición asistida.

Este manual recorre el núcleo didáctico: conceptos, paisaje, capas, fichas del recorte y escenarios del canal. Quedan fuera el inventario completo de service domains, las definiciones oficiales de cada operación y cualquier plantilla del repositorio.

### Qué aporta el paisaje 14.0

| Pieza | Qué aporta en este manual |
| --- | --- |
| Service Landscape | Un mapa para encontrar capacidades, no un organigrama. |
| Service domain | Una responsabilidad de negocio con un dueño. |
| Control record | El hecho que ese dominio gobierna durante su vida. |
| Business scenario | La colaboración de varios dominios en un recorrido. |
| Business Object Model | El vocabulario de los hechos, sin copiar el modelo oficial. |
| Semantic API | El contrato con el que un dominio se ofrece a otro. |
| Wireframe | Un punto de partida para un escenario propio del banco. |

Un equipo puede leer el repositorio oficial después de este manual. El orden inverso también sirve, si ya se conoce el vocabulario. Tratar este texto como si fuera el estándar deja fuera matices que solo el material oficial cubre.

### Qué se adapta y qué se conserva

BIAN es de referencia a propósito. Un banco retail, un banco de inversión o una entidad de pagos pueden usarlo. La adaptación ocurre en cuatro sitios:

| Decisión | Qué se adapta | Qué se conserva |
| --- | --- | --- |
| Alcance | Qué recorridos y dominios entran. | Declarar qué queda fuera. |
| Nombres internos | Cómo el banco llama a sus sistemas. | Distinguir capacidad, sistema y dato. |
| Contratos | El formato de la API del banco. | Que cada dominio publique lo que gobierna. |
| Dueños | Qué sistema cumple hoy cada capacidad. | Que el hecho tenga un solo dueño. |

En Banco Horizonte se conserva el núcleo: un dueño por hecho, el core como registro y el canal como experiencia. Se adapta el vocabulario al canal, al core y a la cámara. Se deja fuera la migración del libro mayor.

### Tres hechos que conviene no mezclar

1. **BIAN es un marco de referencia.** No hay un instalador ni un diagrama obligatorio.
2. **Un service domain no es un microservicio.** El banco puede cumplir un dominio con uno o varios sistemas.
3. **El paisaje nombra capacidades.** El inventario de aplicaciones dice qué existe hoy.

Un equipo que compra una herramienta y espera que «haga BIAN» invierte el orden. Primero se acuerda el vocabulario y el dueño de cada hecho. Después se elige dónde guardar el rastro.

### Métricas públicas de la versión

Las notas de la versión 14.0 publican recuentos del repositorio. Esos números cambian entre versiones y sirven aquí solo para situar el tamaño del marco.

| Artefacto | Lectura didáctica |
| --- | --- |
| Service domains | Cientos de capacidades. Este manual recorta las del canal. |
| Business domains | Agrupaciones estables del paisaje. |
| Escenarios | Recorridos de referencia, no el proceso interno del banco. |
| Semantic APIs | Contratos de referencia para ofrecer un dominio. |
| Control records | El hecho gobernado por cada dominio. |

El recuento exacto vive en las notas oficiales. Este manual no lo reproduce como catálogo. Lo usa para recordar que el paisaje es amplio y que un proyecto de canal solo necesita un recorte.

## Arquitectura de empresa y de solución

Una **arquitectura de empresa** recorre la organización: capacidades, procesos, datos, aplicaciones y tecnología, y las relaciones entre ellos. En un banco incluye canales, core, pagos, riesgo, identidad y el centro de datos. BIAN es un mapa de referencia de ese nivel.

Una **arquitectura de solución** baja a un problema concreto. En este repositorio, esa solución es el canal digital de consulta y pagos. La guía de banca describe esa solución. Este manual usa BIAN para situarla: qué capacidad del banco habilita, qué dato sigue en el core y qué queda fuera.

| Nivel | Pregunta | En Banco Horizonte |
| --- | --- | --- |
| Empresa | Qué debe poder hacer el banco y con qué paisaje. | Canales, core, pagos, identidad, riesgo. |
| Solución | Cómo un conjunto de sistemas resuelve un recorrido. | Canal en AWS, core on-premise, cámara. |
| Software | Cómo se parte un servicio por dentro. | Servicio de transferencias, outbox, adaptadores. |

BIAN pide nombrar la capacidad antes de nombrar el sistema. Un canal nuevo que ignore Current Account, Position Keeping o el riel deja un hueco de empresa, aunque el diagrama de componentes se vea completo.

### Paisaje, recorte y capacidad

El **paisaje** es el conjunto de service domains que BIAN reconoce como referencia. Un **recorte** es la parte de ese paisaje que un trabajo necesita: retail digital, por ejemplo. Una **capacidad** es lo que el banco debe poder hacer, con independencia del sistema que hoy lo sostiene.

En este manual, el paisaje de partida incluye core, IdP y canales actuales. El recorte es el canal de consulta y pagos. Las capacidades del alcance son autenticar el acceso a las cuentas, consultar posición, transferir dentro del banco y pagar a otro banco.

Trabajar solo a nivel de solución, sin nombrar la capacidad, produce un proyecto de canal que nadie puede situar en el banco. Trabajar solo a nivel de empresa, sin bajar al recorrido, produce un mapa que desarrollo no puede construir.

### BIAN y el sistema de registro

BIAN ayuda a nombrar. El core real del banco dice qué contrato existe hoy. El continuum de TOGAF y el paisaje de BIAN se complementan: uno gobierna el cambio; el otro nombra la capacidad.

En Banco Horizonte, Position Keeping y la parte contable del pago viven en el core. El canal puede proyectar Current Account y guardar Payment Order. Esa proyección no convierte al canal en dueño del saldo.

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

1. **Inicio de sesión.** La app lleva al cliente al IdP. El IdP pide un segundo factor y emite un token. El borde comprueba firma, emisor, audiencia y vigencia. El servicio recibe el sujeto y la cuenta; guarda la contraseña fuera de su alcance.
2. **Consulta de saldo.** El servicio mira una caché de vida corta. Si el dato sigue vigente, lo devuelve marcado como informativo. Si no, pregunta al core y guarda la respuesta unos segundos. Un débito usa el dato del core.
3. **Transferencia interna.** El cliente mueve dinero entre cuentas del mismo banco. El canal valida y llama al core. El core contabiliza el débito y el crédito en la misma operación. La respuesta al cliente espera ese resultado, con un tiempo de espera acotado.
4. **Pago interbancario.** El canal valida, pide al core que reserve los fondos y guarda la orden junto con el pendiente. Responde al cliente que la orden fue aceptada. Una cola entrega ese pendiente al adaptador. Si la cámara no acusa, el mensaje vuelve a la cola y se reintenta con la misma clave. Si los intentos se agotan, el mensaje queda apartado y la orden pasa a revisión: la reserva sigue en el core y el cargo permanece único. El resultado posterior confirma el débito o libera la reserva.

### Reglas de dinero

1. El canal guarda la orden, la clave de idempotencia y la referencia al asiento que devuelve el core. El libro mayor permanece en el core.
2. Toda orden lleva una clave de idempotencia. Si la misma clave vuelve, el canal repite la respuesta ya guardada y el core recibe la misma clave de negocio.
3. El saldo en caché informa. Un débito se autoriza con el dato del core.
4. La transferencia interna termina cuando el core contabiliza. El pago interbancario termina cuando la cámara liquida o rechaza. Si los reintentos se agotan, la orden pasa a revisión y la reserva sigue en el core.
5. El número de cuenta que el canal muestra o guarda va enmascarado.
6. Publicar una versión del canal deja el libro mayor en su sitio.

Si un service domain contradice una de estas reglas, el recorte está mal, y la regla permanece.

### Qué nombra BIAN en este caso

La guía de banca ya usa cinco nombres. Este manual los conserva para que las tres guías se lean juntas, y más adelante explica cómo el paisaje 14.0 reordena el área de pagos.

| Nombre en la guía de banca | Qué nombra en el caso |
| --- | --- |
| Current Account | La cuenta a la vista. El canal la proyecta. El saldo oficial está en el core. |
| Position Keeping | El registro de posiciones y asientos. El canal guarda la referencia. |
| Payment Order | La instrucción de pago que guarda el canal. |
| Payment Execution | El cumplimiento: dentro del banco, o reserva, riel y confirmación. |
| Customer Access Entitlement | Qué cuentas puede usar el cliente ya autenticado. |

El IdP prueba quién es el cliente. Customer Access Entitlement dice qué puede mover. Esas dos preguntas permanecen separadas.

## Conceptos núcleo

BIAN nombra piezas que se repiten en todo el paisaje. Conviene fijarlas antes de recorrer las fichas.

| Concepto | En este documento |
| --- | --- |
| Service domain | Capacidad de negocio con una sola responsabilidad y un dueño. |
| Business area | Agrupación amplia del paisaje, útil para orientarse. |
| Business domain | Agrupación intermedia. Reúne service domains afines. |
| Functional pattern | Patrón de comportamiento del dominio: administrar, cumplir, registrar. |
| Generic artifact | Tipo de hecho que el patrón gobierna. |
| Control record | Instancia del hecho que el dominio mantiene durante su vida. |
| Behavior qualifier | Aspecto del control record: estado, parte, condición. |
| Service operation | Acción sobre el control record: iniciar, actualizar, consultar, ejecutar. |
| Business scenario | Colaboración de varios dominios para un resultado de negocio. |
| Wireframe | Escenario de partida que el banco adapta. |
| Business Object Model | Vocabulario de objetos de negocio del marco. |
| Semantic API | Contrato de referencia para ofrecer un service domain. |
| Service connection | Relación por la que un dominio usa a otro. |
| Landscape | Mapa de referencia de los service domains. |

Un equipo que usa estos nombres puede conversar con negocio, arquitectura y desarrollo sin traducir cada vez «el microservicio de saldo» por «la cuenta».

### Service domain

Un **service domain** es una capacidad elemental. Tiene un propósito, un control record y un conjunto de operaciones. Su valor está en la frontera: qué gobierna y qué deja a otro dominio.

En Banco Horizonte, Payment Order gobierna la instrucción. Position Keeping gobierna el asiento. Si el canal escribe el asiento «para ir más rápido», la frontera se rompe aunque la pantalla funcione.

Un service domain se reconoce por tres pruebas:

1. Se puede decir, en una frase, qué hecho gobierna.
2. Otro dominio puede usarlo sin conocer su implementación.
3. El hecho tiene un ciclo de vida que alguien debe cerrar.

Si una pieza falla esas pruebas, suele ser una aplicación, un paso de proceso o un dato compartido, y todavía no un service domain.

### Control record

El **control record** es el hecho que el dominio mantiene. Current Account mantiene la cuenta. Payment Order mantiene la orden. Position Keeping mantiene la posición.

El control record tiene identidad, estado y reglas. No es la tabla de la base de datos, aunque un sistema pueda persistirlo así. Tampoco es el mensaje de la API. El mensaje transporta una vista del hecho. El dueño decide si el hecho cambia.

En el pago interbancario hay al menos dos control records a la vez: la orden, en el canal, y la reserva o el asiento, en el core. Confundirlos produce un segundo libro.

### Behavior qualifier y service operation

Un **behavior qualifier** recorta un aspecto del control record. En una orden, el estado, el beneficiario o la clave de idempotencia pueden tratarse como aspectos. Una **service operation** actúa sobre el control record o sobre uno de esos aspectos: iniciar la orden, consultar el saldo, ejecutar la reserva.

Este manual nombra operaciones de forma didáctica: iniciar, consultar, actualizar, ejecutar, recuperar. El repositorio oficial detalla el catálogo de cada dominio. Un diseño del banco puede publicar menos operaciones, siempre que el hecho siga teniendo dueño.

### Functional pattern y generic artifact

El **functional pattern** describe cómo se comporta el dominio. Unos dominios administran un directorio. Otros cumplen un procedimiento. Otros registran una posición. El **generic artifact** nombra el tipo de hecho: un acuerdo, una instrucción, un registro.

Esas dos piezas ayudan a no inventar un dominio por cada pantalla. Si dos pantallas gobiernan el mismo tipo de hecho con el mismo patrón, suelen hablar del mismo service domain.

### Escenario, wireframe y conexión

Un **business scenario** encadena service domains para un resultado. El inicio de sesión, la consulta y los dos pagos de este caso son escenarios. Un **wireframe** es un escenario de referencia que el banco adapta. Una **service connection** dice que un dominio usa a otro: Payment Order usa Position Keeping cuando pide la reserva.

El escenario no sustituye el diagrama de secuencia de la solución. El escenario nombra capacidades. La secuencia de la guía de banca nombra sistemas y mensajes.

<figure class="reducida">
<img src="../diagramas/export/bian-anatomia.svg" alt="Anatomía de un service domain">
<figcaption>Figura 1. Anatomía de un service domain. El dominio nombra la capacidad. El control record nombra el hecho. La operación cambia o consulta ese hecho. Fuente editable: <code>diagramas/uml/bian-anatomia.puml</code>.</figcaption>
</figure>

### Interesado, preocupación y vista

BIAN no sustituye el mapa de interesados de TOGAF. Sí cambia la conversación: el interesado pregunta por una capacidad y por el dueño del hecho.

| Interesado | Preocupación | Vista útil |
| --- | --- | --- |
| Cliente | Ver saldo y pagar sin doble cargo. | Recorrido y estados de la orden. |
| Retail | Un canal con las mismas reglas que el core. | Escenarios y capacidades. |
| Core | Seguir siendo dueño del asiento. | Dueños y control records. |
| Riesgo | Límites, rastro y revisión. | Orden, reserva y estados. |
| Operaciones | Reintentos, cola y revisión. | Pago interbancario y riel. |
| Arquitectura | Recorte, fronteras y contratos. | Paisaje recortado y fichas. |

Una vista que solo muestra microservicios deja fuera al interesado de negocio. Una vista que solo muestra capacidades deja fuera a quien debe desplegar.

## El paisaje de servicios

El **Service Landscape** es la estructura de referencia que agrupa los service domains para encontrarlos. Distintos criterios producen distintos dibujos del mismo conjunto. Este manual usa un recorte didáctico: referencia, ventas y servicio, operaciones, riesgo y soporte.

<figure class="reducida">
<img src="../diagramas/export/bian-paisaje.svg" alt="Paisaje recortado de Banco Horizonte">
<figcaption>Figura 2. Paisaje recortado. Cada caja agrupa capacidades que el canal necesita nombrar. El dibujo no inventaría el paisaje oficial. Fuente editable: <code>diagramas/uml/bian-paisaje.puml</code>.</figcaption>
</figure>

### Cómo leer el paisaje

El paisaje se lee de lo amplio a lo concreto.

1. El área orienta: ¿esto es referencia, canal, operación, riesgo o soporte?
2. El business domain acota: pagos, cuentas, clientes, producto.
3. El service domain nombra la capacidad elemental.
4. El control record dice qué hecho se gobierna.
5. El escenario dice con quién colabora.

Saltar al service domain sin saber el área produce un inventario. Quedarse en el área sin bajar al hecho produce un mapa decorativo.

### Áreas del recorte

| Área didáctica | Qué reúne | En Banco Horizonte |
| --- | --- | --- |
| Referencia | Datos maestros de cliente, producto y cuenta. | Identidad de la cuenta y del titular. |
| Ventas y servicio | Canal, acceso y relación con el cliente. | App, sesión y cuentas habilitadas. |
| Operaciones | Pagos, posiciones y cumplimiento. | Orden, reserva, asiento y riel. |
| Riesgo y control | Límites, fraude y rastro. | Clave, revisión y auditoría. |
| Soporte | Piezas que sostienen la operación. | Cola, archivo de órdenes, enlace al core. |

Estas áreas son una lectura de trabajo. El paisaje oficial usa su propia partición. Lo que se conserva es la disciplina: cada capacidad tiene un sitio y un dueño.

### Business domains que toca el canal

El canal de este caso toca, como mínimo, estos agrupamientos de trabajo:

| Agrupamiento | Capacidades del recorte |
| --- | --- |
| Canal y acceso | Sesión, entitlement de cuentas, consentimiento de uso. |
| Cuentas | Current Account y la proyección enmascarada. |
| Pagos | Orden, iniciación, cumplimiento, confirmación, riel. |
| Posiciones | Position Keeping, reserva y liberación. |
| Cliente | Party de referencia, sin rediseñar el maestro. |

Un recorte que incluye tarjetas, créditos o tesorería abre otros business domains. Este manual los deja fuera y lo declara.

### Qué queda fuera del recorte

- Migración del libro mayor.
- Rediseño del IdP, del core y de la cámara.
- Tarjetas, créditos, inversiones y seguros.
- Contact center, salvo la consulta del estado de la orden.
- El catálogo completo de service domains de BIAN 14.0.

Declarar lo que queda fuera evita que el canal se convierta en un segundo core.

### Paisaje de referencia y paisaje del banco

El paisaje de BIAN es de referencia. El paisaje del banco es el conjunto de capacidades que esa institución reconoce, con sus sistemas actuales. El trabajo de arquitectura consiste en mapear uno sobre el otro.

| Pregunta | Paisaje BIAN | Paisaje de Banco Horizonte |
| --- | --- | --- |
| Qué se nombra | Service domains de referencia. | Capacidades y sistemas reales. |
| Quién es dueño | El dominio, en el marco. | El core, el canal o un tercero. |
| Qué se implementa | Un contrato de referencia. | APIs, colas y el core actual. |
| Qué se deja fuera | Dominios ajenos al recorte. | Libro, IdP y cámara como sistemas a reescribir. |

Un mapeo honesto admite huecos: el core puede cumplir varios service domains a la vez. Eso es habitual. Lo que se evita es que dos sistemas escriban el mismo hecho.

## Modelo de capacidades

El **Business Capability Model** de BIAN describe lo que un banco debe poder hacer, con independencia de la aplicación. El service domain es la pieza elemental de ese modelo. Una capacidad de nivel superior agrupa varios dominios: «pagar a otro banco» usa orden, reserva, riel y posición.

En 14.0, el grupo de trabajo del modelo de capacidades sigue reestructurando la presentación de la cadena de valor y el uso de value streams. Ese trabajo, según las notas públicas, aún no cierra en el repositorio. Este manual usa capacidades de forma didáctica y no reproduce un mapa oficial de value streams.

### Capacidad, proceso y servicio

| Pieza | Pregunta | Ejemplo |
| --- | --- | --- |
| Capacidad | Qué debe poder hacer el banco. | Transferir entre cuentas propias. |
| Proceso | Cómo se encadenan pasos y decisiones. | Validar, asentar, informar. |
| Service domain | Quién gobierna cada hecho. | Payment Order, Position Keeping. |
| Servicio de aplicación | Qué API o cola ofrece el sistema. | API de órdenes, API de saldo. |

Un proceso puede cruzar varios dominios. Un dominio puede servir a varios procesos. Esa independencia es la razón de nombrar capacidades.

### Capacidades del alcance

| Capacidad | Resultado observable | Dominios que colaboran |
| --- | --- | --- |
| Abrir sesión | Sujeto válido y cuentas habilitadas. | IdP, Customer Access Entitlement, Current Account. |
| Consultar posición | Saldo visible, marcado según origen. | Current Account, Position Keeping. |
| Transferir en el banco | Débito y crédito en el core. | Payment Order, Payment Execution, Position Keeping. |
| Pagar a otro banco | Liquidado, rechazado o en revisión. | Payment Order, Payment Execution, Position Keeping, riel. |
| Dejar rastro | Sujeto, orden, clave y asiento explicables. | Canal, core y registro de operación. |

Cada capacidad cierra con un resultado. Una pantalla que muestra un botón, sin el resultado, todavía no cumple la capacidad.

### Value stream didáctico del canal

Un value stream describe el valor de punta a punta. En este caso, el valor es que el cliente mueva o consulte su dinero con reglas estables.

1. El cliente se identifica.
2. El banco reconoce qué cuentas puede usar.
3. El cliente consulta o instruye.
4. El banco reserva o asienta.
5. Si hay otro banco, el riel liquida o rechaza.
6. El cliente ve un estado que coincide con el libro o con la reserva.

Ese flujo no es un value stream oficial de BIAN. Es una lectura de trabajo para no perder el resultado mientras se nombran dominios.

## Escenarios de negocio y wireframes

Un **business scenario** describe cómo colaboran los service domains para un resultado. BIAN publica escenarios de referencia. El banco escribe los suyos cuando el recorrido, el riel o las reglas locales cambian el detalle.

Los **wireframes** de 13.0 y 14.0 sirven como punto de partida. Las notas de 14.0 mencionan wireframes nuevos de pagos, seguros y un escaparate de composición asistida. Este manual no copia esos diagramas. Toma la idea: partir de un escenario de referencia y adaptarlo al banco.

### Anatomía de un escenario didáctico

| Campo | Qué se escribe |
| --- | --- |
| Resultado | Qué queda verdadero al cerrar. |
| Disparador | Quién inicia y con qué intención. |
| Dominios | Qué service domains colaboran. |
| Hechos | Qué control records cambian. |
| Dueños | Qué sistema guarda cada hecho. |
| Cierre | Liquidado, rechazado, en revisión o consultado. |
| Fuera | Qué no entra en este escenario. |

Un escenario sin cierre deja al cliente y a operaciones con estados distintos.

### Wireframe y escenario del banco

| Pieza | Origen | Uso en Banco Horizonte |
| --- | --- | --- |
| Wireframe | Referencia BIAN. | Punto de partida del pago. |
| Escenario del banco | Adaptación local. | Cámara del país, reserva, revisión. |
| Secuencia de solución | Guía de banca. | Sistemas, colas y tiempos. |
| Vista 4+1 | Guía 4+1. | Lo que lee cada interesado. |

El wireframe no se implementa tal cual. El escenario del banco no se dibuja sin nombrar dominios. La secuencia no se dibuja sin nombrar sistemas.

### Escenarios de este manual

Los cuatro recorridos se trabajan más adelante como escenarios completos. Aquí basta el mapa:

| Escenario | Cierre | Hecho que no puede duplicarse |
| --- | --- | --- |
| Inicio de sesión | Sesión abierta con cuentas habilitadas. | El sujeto autenticado. |
| Consulta de saldo | Dato visible e informativo. | El saldo oficial. |
| Transferencia interna | Débito y crédito en el core. | El asiento. |
| Pago interbancario | Liquidado, rechazado o en revisión. | El cargo y la reserva. |

## Business Object Model

El **Business Object Model** es el vocabulario de objetos de negocio de BIAN. Los control records se vinculan a ese modelo: cada elemento del hecho tiene un tipo, y ese tipo se asocia a un objeto, un dato o una enumeración.

Este manual no reproduce el modelo oficial. Usa un vocabulario mínimo para el recorte:

| Objeto de trabajo | Qué representa | Dueño en el caso |
| --- | --- | --- |
| Cliente | Persona autenticada. | IdP y maestro del banco. |
| Cuenta | Cuenta a la vista. | Current Account en el core. |
| Cuenta vista | Proyección enmascarada. | Canal. |
| Orden de pago | Instrucción del cliente. | Payment Order en el canal. |
| Clave de idempotencia | Identidad de negocio de la orden. | Canal y core. |
| Reserva | Fondos apartados. | Position Keeping. |
| Asiento | Movimiento contable. | Position Keeping. |
| Referencia de asiento | Identificador que devolvió el core. | Canal. |
| Resultado del riel | Acuse, liquidación o rechazo. | Cámara, interpretado por el banco. |

Un objeto de trabajo no es una clase de implementación. La guía de banca muestra `OrdenDePago` y `CuentaVista` como vocabulario de la solución. Esas clases apuntan a los hechos. El asiento permanece en el core.

### Hecho, proyección y mensaje

Conviene distinguir tres formas del mismo tema:

1. **Hecho.** El saldo oficial, el asiento, la reserva. Vive donde está el dueño.
2. **Proyección.** La cuenta vista, el saldo en caché. Sirve para informar.
3. **Mensaje.** El JSON de la API, el evento de la cola. Transporta una vista.

Un mensaje que se guarda como si fuera el hecho crea un segundo libro. Una proyección que autoriza un débito usa un dato que ya pudo caducar.

### ISO 20022 como vocabulario de pagos

Las notas de 14.0 destacan más vínculos con ISO 20022. Ese estándar nombra mensajes de pago. BIAN nombra capacidades. Un banco puede usar ambos: BIAN para el dueño del hecho, ISO 20022 para el mensaje que viaja al riel.

En Banco Horizonte, la cámara es un riel genérico. Un proyecto real sustituye ese riel por el del país y alinea el mensaje. El dueño de la orden y del asiento no cambia por el formato del mensaje.

## Semantic APIs y conexiones

Una **Semantic API** es el contrato de referencia con el que un service domain se ofrece. 14.0 publica un conjunto de esas APIs, alineado con la racionalización de operaciones. El banco puede partir de ese contrato y adaptarlo. Lo que se conserva es la semántica: la operación actúa sobre el hecho del dominio.

### Qué debe decir un contrato del recorte

| Campo | Ejemplo en la consulta de saldo |
| --- | --- |
| Dominio | Current Account, con lectura a Position Keeping. |
| Operación | Consultar la posición de una cuenta. |
| Entrada | Sujeto, cuenta enmascarada o identificador interno. |
| Salida | Saldo, moneda, momento y marca de origen. |
| Error | Cuenta no habilitada, core no disponible. |
| Dueño | El core. El canal proyecta. |

Un contrato que devuelve el saldo y, en la misma llamada, autoriza un débito mezcla consulta y pago.

### Conexiones del recorte

| Consumidor | Proveedor | Para qué |
| --- | --- | --- |
| Canal | IdP | Validar el token. |
| Canal | Customer Access Entitlement | Saber qué cuentas puede mover. |
| Canal | Current Account | Leer la cuenta y el saldo informativo. |
| Payment Order | Payment Execution | Cumplir la instrucción. |
| Payment Execution | Position Keeping | Reservar, asentar o liberar. |
| Payment Execution | Cámara | Enviar el pago interbancario. |
| Contact center | Payment Order | Ver el estado, incluida la revisión. |

Cada conexión tiene un sentido. El core no llama al canal para escribir el libro. La cámara no escribe la orden del canal.

### Idempotencia en el contrato

Toda orden lleva una clave. El contrato de Payment Order acepta la clave. Si la clave ya existe, devuelve el resultado guardado. El contrato hacia el core lleva la misma clave de negocio. Así un reintento de red no crea una segunda orden ni un segundo asiento.

La clave es un aspecto del control record de la orden. También es una regla de dinero del caso. El contrato la hace visible.

## Capas de experiencia, negocio y datos

BIAN se usa a menudo con tres capas de trabajo. La **experiencia** recoge el recorrido y elige qué capacidad llamar. El **negocio** gobierna los hechos. Los **datos** de registro permanecen con su dueño.

<figure>
<img src="../diagramas/export/bian-capas.svg" alt="Capas de experiencia, negocio y datos">
<figcaption>Figura 3. Capas del recorte. La experiencia elige la capacidad. El negocio gobierna el hecho. Los datos de registro permanecen con su dueño. Fuente editable: <code>diagramas/mermaid/bian/capas.mmd</code>.</figcaption>
</figure>

### Experiencia

La experiencia es la app, el BFF y, si existe, la capa multiagente. Recoge la intención del cliente y llama a las APIs del canal. Puede componer un recorrido. El asiento sigue en el core.

| Pieza de experiencia | Qué hace | Qué deja a otro |
| --- | --- | --- |
| App | Presenta y envía. | Calcular el libro. |
| BFF | Adapta la app a las APIs. | Guardar el asiento. |
| Agente | Interpreta y llama a las mismas APIs. | Abrir otro camino al core. |

La capa multiagente de la guía de banca cambia quién elige la combinación. Los service domains permanecen.

### Negocio

El negocio de este caso son las capacidades: entitlement, cuenta, orden, ejecución y posición. Pueden cumplirse en el canal o en el core. El criterio es el hecho, no el servidor.

| Capacidad | Dónde se cumple en el caso |
| --- | --- |
| Customer Access Entitlement | Core, consultado por el canal. |
| Current Account | Core; el canal proyecta. |
| Payment Order | Canal. |
| Payment Execution | Canal, core y cámara, según el tramo. |
| Position Keeping | Core. |

### Datos

Los datos contables siguen en el core. El canal guarda la orden y una proyección enmascarada. La caché de saldo es informativa y de vida corta.

| Dato | Dueño | Copia permitida |
| --- | --- | --- |
| Saldo oficial | Position Keeping | Caché informativa. |
| Asiento | Position Keeping | Referencia en el canal. |
| Orden | Payment Order | Consulta de estado. |
| Número de cuenta | Current Account | Máscara en el canal. |
| Token | IdP | El canal valida; no guarda la contraseña. |

### Por qué las capas evitan el segundo libro

Si la experiencia escribe el saldo, el dato de pantalla se convierte en registro. Si el negocio del canal asienta «en local» y luego sincroniza, hay dos verdades. Las capas recuerdan el orden: la experiencia pide, el negocio decide, el dueño escribe.

## Correspondencia con BIAN 14.0 y con la guía de banca

La guía de banca nombra Payment Order y Payment Execution. En 14.0, esos dos service domains, junto con Payment Instruction, pasan a ciclo **Obsolete**. Las notas anuncian sucesores para la versión siguiente: Payment Confirmation, Payment Settlement y Payment Order Initiation. También aparecen Payment Rail, Payment Orchestration, Payment Confirmation y Payment Settlement como piezas nuevas o renombradas del área de pagos.

Este manual conserva los nombres de la guía de banca para leer el caso. Un diseño nuevo consulta el paisaje 14.0 y sus sucesores. La tabla siguiente es didáctica: alinea el repositorio con la lectura 14.0, sin reescribir las otras guías.

<figure class="ancha">
<img src="../diagramas/export/bian-pagos-14.svg" alt="Correspondencia de pagos entre la guía de banca y BIAN 14.0">
<figcaption>Figura 4. Correspondencia didáctica de pagos. Este repositorio conserva los nombres de la guía de banca. Un diseño nuevo lee los sucesores de 14.0. Fuente editable: <code>diagramas/uml/bian-pagos-14.puml</code>.</figcaption>
</figure>

### Tabla de correspondencia

| Guía de banca | Lectura 14.0 | En Banco Horizonte |
| --- | --- | --- |
| Payment Order | Obsolete; sucesor anunciado Payment Confirmation. | El canal guarda la instrucción y su estado. |
| Payment Execution | Obsolete; sucesor anunciado Payment Settlement. | Reserva, riel y confirmación o liberación. |
| Payment Instruction | Obsolete; sucesor anunciado Payment Order Initiation. | El cliente inicia la orden desde la app. |
| Cámara | Payment Rail, en la lectura nueva. | Riel interbancario, fuera del banco. |
| Orquestación del pago | Payment Orchestration. | El canal coordina reserva, cola y estado. |
| Current Account | Permanece como nombre de trabajo. | Cuenta a la vista en el core. |
| Position Keeping | Permanece como nombre de trabajo. | Asiento y reserva en el core. |
| Customer Access Entitlement | Permanece como nombre de trabajo. | Cuentas que el cliente puede mover. |

### Cómo leer un nombre Obsolete

Un ciclo Obsolete en 14.0 avisa de una reordenación. El nombre sigue siendo útil para leer documentos anteriores, incluida la guía de banca. Un diseño que empiece hoy debe mirar el sucesor y el contrato vigente del repositorio.

En este manual, las fichas de Payment Order y Payment Execution explican el recorte del caso. Las fichas de Payment Order Initiation, Payment Confirmation, Payment Settlement, Payment Rail y Payment Orchestration explican la lectura 14.0. El hecho no cambia: la orden vive en el canal y el asiento vive en el core.

### Otros cambios públicos de 14.0 que tocan el recorte

| Cambio | Lectura para este manual |
| --- | --- |
| Payment Initiation pasa a Payment Order Initiation. | La iniciación es un paso distinto de guardar la orden. |
| Payment Rail Operations pasa a Payment Rail. | La cámara se nombra como riel. |
| Customer Consent aparece como service domain nuevo. | El consentimiento de uso se puede nombrar aparte de la sesión. |
| Payee Management aparece como service domain nuevo. | El beneficiario puede tener dueño propio en un diseño nuevo. |
| Más vínculos con ISO 20022. | El mensaje al riel puede alinearse sin mover el dueño del asiento. |

Estos nombres se citan como referencia pública. Las fichas siguientes los usan de forma didáctica.

## Fichas de los service domains

Cada ficha usa la misma forma: responsabilidad, control record, operaciones, colaboración, el ejemplo del Banco Horizonte y el error frecuente. Las fichas cubren el recorte. El repositorio oficial cubre el resto del paisaje.

El mapa de dueños resume el recorte: el canal guarda la orden y una vista enmascarada; el core escribe el asiento; la cámara es el riel. Las fichas siguientes detallan cada capacidad.

## Current Account

Current Account gobierna la cuenta a la vista. El cliente la reconoce por un número. El banco la reconoce por un identificador interno, un titular, una moneda y un estado.

#### Responsabilidad

Mantener la cuenta como acuerdo de servicio: quién es el titular, qué estado tiene y cómo se consulta. El saldo contable se lee de Position Keeping. Current Account no se convierte en un segundo libro.

#### Control record

La cuenta. Aspectos útiles: titular, moneda, estado, identificadores y condiciones de uso. El número que ve el canal va enmascarado.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Consultar | Devuelve la cuenta y, si hace falta, el saldo leído del registro. |
| Recuperar identificadores | Entrega el identificador interno a un dominio autorizado. |
| Actualizar condiciones | Cambia un aspecto de la cuenta, fuera de este recorte. |

#### Colaboración

Customer Access Entitlement pregunta qué cuentas puede usar el cliente. Position Keeping aporta la posición. Payment Order usa la cuenta como origen o destino interno.

#### En el ejemplo del Banco Horizonte

La consulta de saldo es una lectura de Current Account. El canal guarda una proyección enmascarada. Si la caché está vigente, informa con ese dato. Si no, pregunta al core. Un débito pide el dato al core.

#### Error frecuente

Tratar la proyección del canal como la cuenta. La proyección informa. El dueño de la cuenta y del saldo sigue en el core.

<figure class="duenos">
<img src="../diagramas/export/bian-duenos.svg" alt="Dueños del recorte entre canal y core">
<figcaption>Figura 5. Dueños del recorte. El canal guarda la orden y una vista enmascarada. El core escribe el asiento. La cámara es el riel. Fuente editable: <code>diagramas/uml/bian-duenos.puml</code>.</figcaption>
</figure>

## Position Keeping

Position Keeping gobierna la posición y el asiento. Es el registro de lo que el banco debe y tiene en esa cuenta, en el recorte de este caso.

#### Responsabilidad

Registrar débitos, créditos, reservas y liberaciones. Entregar el saldo oficial. Conservar la historia que auditoría necesita.

#### Control record

La posición de la cuenta. Aspectos útiles: saldo disponible, saldo reservado, asientos y referencias.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Consultar posición | Devuelve el saldo oficial. |
| Reservar | Aparta fondos sin cerrar aún el pago interbancario. |
| Asentar | Escribe débito y crédito. |
| Liberar | Devuelve una reserva cuando el pago se rechaza. |
| Confirmar | Convierte la reserva en débito cuando el riel liquida. |

#### Colaboración

Payment Execution pide reserva, asiento o liberación. Current Account lee la posición para informar. El canal guarda solo la referencia del asiento.

#### En el ejemplo del Banco Horizonte

La transferencia interna asienta débito y crédito juntos. El pago interbancario reserva primero. Si la cámara liquida, se confirma el débito. Si rechaza, se libera. Si la orden queda en revisión, la reserva sigue intacta.

#### Error frecuente

Dejar que el canal escriba un saldo «provisional» que operaciones trate como oficial. La referencia del asiento no es el asiento.

## Customer Access Entitlement

Customer Access Entitlement dice qué cuentas puede usar el cliente ya autenticado. El IdP prueba quién es. Este dominio prueba qué puede mover.

#### Responsabilidad

Resolver el conjunto de cuentas habilitadas para un sujeto, un canal y un momento. Aplicar bloqueos, mandatos o restricciones de uso.

#### Control record

El entitlement del cliente sobre sus cuentas. Aspectos útiles: sujeto, cuentas, canal, vigencia y motivo de un rechazo.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Consultar | Devuelve las cuentas habilitadas. |
| Comprobar | Dice si una cuenta concreta puede usarse en ese recorrido. |
| Registrar un cambio | Actualiza el entitlement, fuera del recorte diario del canal. |

#### Colaboración

El canal, después de validar el token, pregunta a este dominio. Current Account aporta la cuenta. Payment Order exige que la cuenta de origen esté habilitada.

#### En el ejemplo del Banco Horizonte

Tras el inicio de sesión, el canal no asume que el sujeto puede mover cualquier cuenta que recuerde la app. Pregunta el entitlement. Una cuenta bloqueada no entra en una orden, aunque el token sea válido.

#### Error frecuente

Usar el token como si fuera el entitlement. El token dice quién llama. El entitlement dice qué puede hacer con las cuentas.

## Customer Consent

Customer Consent, nombrado en 14.0, gobierna el consentimiento del cliente para un uso concreto: compartir un dato, iniciar un pago o mantener un permiso.

#### Responsabilidad

Registrar, consultar y revocar un consentimiento. Dejar rastro de qué se aceptó, cuándo y para qué finalidad.

#### Control record

El consentimiento. Aspectos útiles: sujeto, finalidad, vigencia, canal y estado.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Registrar | Guarda un consentimiento nuevo. |
| Consultar | Dice si el uso está permitido. |
| Revocar | Cierra el consentimiento. |

#### Colaboración

La experiencia recoge la aceptación. Payment Order Initiation puede exigir un consentimiento vigente. El entitlement de cuentas sigue siendo otra pregunta.

#### En el ejemplo del Banco Horizonte

El recorte actual autentica y comprueba entitlement. Un diseño nuevo puede exigir consentimiento explícito antes de un pago a un beneficiario nuevo. El consentimiento no sustituye la reserva ni el asiento.

#### Error frecuente

Guardar un «acepto» en la app sin dueño ni vigencia. Un consentimiento sin control record no se puede revocar con rastro.

## Party Reference Data Directory

Este dominio de referencia mantiene los datos maestros de la parte: identidad de negocio del cliente, más allá de la sesión.

#### Responsabilidad

Ofrecer la referencia estable del cliente a otros dominios. El canal no se convierte en maestro de clientes.

#### Control record

La ficha de referencia de la parte. Aspectos útiles: identificador, nombre de uso y estado.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Consultar | Devuelve la referencia autorizada. |
| Recuperar | Entrega un identificador interno a un dominio de confianza. |

#### Colaboración

Customer Access Entitlement y Current Account usan la referencia. El IdP autentica un sujeto que debe poder alinearse con esa referencia.

#### En el ejemplo del Banco Horizonte

El recorte no rediseña el maestro. Declara que el canal no crea un cliente paralelo. Si el token trae un sujeto, ese sujeto debe corresponder a la parte que el core reconoce.

#### Error frecuente

Crear un cliente «digital» distinto del titular del core. El canal atiende a la misma parte.

## Payment Order Initiation

Payment Order Initiation, nombre 14.0 que sucede a Payment Initiation, gobierna el arranque de la instrucción: el cliente expresa la intención de pagar.

#### Responsabilidad

Recoger y validar el inicio de la orden: origen, destino, monto, moneda y canal. Entregar una iniciación aceptada al dominio que guarda la orden.

#### Control record

La iniciación. Aspectos útiles: sujeto, canal, momento y datos mínimos de la instrucción.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Iniciar | Registra la intención. |
| Validar | Comprueba datos mínimos y entitlement. |
| Entregar | Pasa la iniciación aceptada a la orden. |

#### Colaboración

La experiencia inicia. Customer Access Entitlement y, si aplica, Customer Consent condicionan. Payment Order, o Payment Confirmation en la lectura nueva, guarda el hecho durable.

#### En el ejemplo del Banco Horizonte

La app envía la orden. El BFF valida el token y los datos. Ese tramo es la iniciación. Guardar la orden con su clave es el paso siguiente.

#### Error frecuente

Tratar el toque en la pantalla como si la orden ya existiera. Sin control record durable, un reintento puede duplicar la intención.

## Payment Order

Payment Order, nombre que usa la guía de banca, gobierna la instrucción de pago. En 14.0 ese dominio figura como Obsolete, con Payment Confirmation como sucesor anunciado. El hecho del caso permanece: el canal guarda la orden.

#### Responsabilidad

Crear, consultar y actualizar la orden. Conservar la clave de idempotencia, el estado y la referencia al asiento. Informar al cliente y a operaciones.

#### Control record

La orden. Aspectos útiles: tipo, monto, origen, destino, clave, estado y referencias.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Iniciar | Crea la orden si la clave es nueva. |
| Consultar | Devuelve el estado. |
| Actualizar | Cambia el estado cuando hay reserva, envío o cierre. |
| Recuperar por clave | Devuelve la orden ya guardada si la clave se repite. |

#### Colaboración

Payment Execution cumple la orden. Position Keeping aporta reserva y asiento. El contact center consulta el estado.

#### En el ejemplo del Banco Horizonte

El servicio de transferencias guarda el Payment Order. La transferencia interna cierra cuando llega la referencia del asiento. El pago interbancario queda aceptado cuando la reserva y el pendiente ya están guardados.

#### Error frecuente

Guardar la orden sin clave, o generar una clave nueva en cada reintento. La misma intención debe reconocerse.

## Payment Confirmation

Payment Confirmation, sucesor anunciado de Payment Order en la lectura 14.0, pone el acento en el ciclo de confirmación de la instrucción: qué se aceptó, qué se informó al cliente y qué queda pendiente.

#### Responsabilidad

Confirmar el estado de la orden hacia el cliente y hacia otros dominios, con un hecho durable. Distinguir aceptada, en curso, liquidada, rechazada y en revisión.

#### Control record

La confirmación de la orden. En el caso, coincide con el ciclo de vida de Payment Order.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Confirmar aceptación | Deja constancia de que la orden existe. |
| Confirmar cierre | Deja constancia del resultado final. |
| Consultar | Entrega el estado confirmado. |

#### Colaboración

Payment Order Initiation entrega la iniciación. Payment Settlement, o Payment Execution en la guía de banca, aporta el resultado del cumplimiento. El canal informa al cliente.

#### En el ejemplo del Banco Horizonte

Cuando el pago interbancario se acepta, el cliente recibe esa confirmación. Cuando la cámara liquida o rechaza, el estado se confirma de nuevo. Si hay revisión, la confirmación lo dice y la reserva sigue en el core.

#### Error frecuente

Confirmar al cliente un pago «hecho» cuando solo está aceptado. La confirmación debe respetar el cierre real del recorrido.

## Payment Execution

Payment Execution, nombre que usa la guía de banca, gobierna el cumplimiento del pago. En 14.0 figura como Obsolete, con Payment Settlement como sucesor anunciado. En el caso, el cumplimiento se reparte: el core asienta o reserva; la cola y la cámara cubren el tramo interbancario.

#### Responsabilidad

Llevar la orden hasta un resultado: asiento interno, o reserva, envío y cierre. Reintentar con la misma clave. Dejar la orden en revisión si el riel no responde.

#### Control record

El cumplimiento. Aspectos útiles: orden, reserva, intentos, acuse y resultado.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Ejecutar interno | Pide el asiento de la transferencia. |
| Reservar | Pide apartar fondos. |
| Enviar | Entrega el pago al riel. |
| Cerrar | Confirma el débito o libera la reserva. |
| Apartar | Deja la orden en revisión. |

#### Colaboración

Payment Order entrega la instrucción. Position Keeping escribe. La cámara acusa, liquida o rechaza.

#### En el ejemplo del Banco Horizonte

La transferencia interna espera el asiento. El pago interbancario acepta cuando hay reserva y pendiente. La cola reintenta. Al agotar intentos, la orden pasa a revisión.

#### Error frecuente

Reintentar con una clave nueva, o liberar la reserva porque la cola se agotó. La revisión conserva la reserva hasta un resultado.

## Payment Settlement

Payment Settlement, sucesor anunciado de Payment Execution, gobierna la liquidación: el cierre económico del pago.

#### Responsabilidad

Cerrar el pago cuando el riel o el propio banco confirman el resultado. Distinguir liquidado, rechazado y pendiente de revisión.

#### Control record

La liquidación. Aspectos útiles: orden, resultado del riel, asiento y momento.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Liquidar | Confirma el débito tras el resultado positivo. |
| Rechazar | Libera la reserva. |
| Dejar pendiente | Mantiene la reserva si no hay resultado. |

#### Colaboración

Payment Rail aporta el resultado interbancario. Position Keeping escribe. Payment Confirmation informa el cierre.

#### En el ejemplo del Banco Horizonte

El core liquida con la cámara. El canal no declara liquidado un pago que solo fue aceptado. Operaciones mira el mismo estado que el cliente.

#### Error frecuente

Liquidar en el canal con un asiento local. La liquidación del caso escribe en Position Keeping.

## Payment Orchestration

Payment Orchestration, service domain nuevo en 14.0, gobierna la coordinación del pago cuando varios dominios deben actuar en orden.

#### Responsabilidad

Encadenar iniciación, orden, reserva, riel y cierre. Conservar el estado de la coordinación. Evitar que cada pieza invente su propio flujo.

#### Control record

La orquestación del pago. Aspectos útiles: orden, paso actual, reintentos y compensación.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Arrancar | Inicia la coordinación de una orden. |
| Avanzar | Pasa al siguiente paso cuando el anterior cierra. |
| Compensar | Pide liberar una reserva si el pago no sigue. |
| Consultar | Devuelve el paso actual. |

#### Colaboración

Usa iniciación, orden, settlement y rail. En la guía de banca, esa coordinación la hace el servicio de transferencias y la cola.

#### En el ejemplo del Banco Horizonte

El outbox y la cola coordinan el envío. La orquestación no escribe el libro. Si un paso falla, la compensación respeta la reserva.

#### Error frecuente

Meter la orquestación dentro de la app. La app inicia. El dueño de la coordinación vive en el canal, con rastro.

## Payment Rail

Payment Rail, nombre 14.0 de lo que antes se llamaba Payment Rail Operations, gobierna el uso del riel: envío, acuse y resultado.

#### Responsabilidad

Entregar el pago al riel, interpretar el acuse y devolver un resultado que el banco pueda liquidar o rechazar.

#### Control record

La operación de riel. Aspectos útiles: clave de negocio, intentos, acuse y resultado.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Enviar | Entrega el pago con la misma clave. |
| Consultar acuse | Recupera el estado en el riel. |
| Registrar resultado | Deja liquidado o rechazado. |

#### Colaboración

Payment Execution o Payment Settlement piden el envío. La cámara, en este caso, es el riel. ISO 20022 puede nombrar el mensaje.

#### En el ejemplo del Banco Horizonte

El adaptador llama a la cámara con la misma clave de negocio. Si no hay acuse, el mensaje reaparece. El riel no escribe la orden del canal ni el libro.

#### Error frecuente

Tratar la cámara como un service domain interno del banco. El riel es un colaborador externo. El banco gobierna su lado del hecho.

## Payee Management

Payee Management, service domain nuevo en 14.0, gobierna el beneficiario: alta, consulta y condiciones de uso.

#### Responsabilidad

Mantener el beneficiario que el cliente usa para pagar. Distinguir un beneficiario conocido de un destino nuevo.

#### Control record

El beneficiario. Aspectos útiles: titular, cuenta destino, banco y estado.

#### Operaciones didácticas

| Operación | Efecto |
| --- | --- |
| Registrar | Da de alta un beneficiario. |
| Consultar | Devuelve los beneficiarios del cliente. |
| Comprobar | Dice si ese destino puede usarse. |

#### Colaboración

Payment Order Initiation usa el beneficiario. Customer Consent puede exigirse en el alta. El pago interbancario necesita un destino válido.

#### En el ejemplo del Banco Horizonte

El recorte actual admite un destino en la orden. Un diseño nuevo puede exigir un beneficiario registrado. El alta no mueve dinero.

#### Error frecuente

Guardar el destino solo en la pantalla. Sin control record, el rastro del pago pierde a quién se pagó.

## Límites, fraude y rastro

El recorte no abre un programa completo de riesgo. Sí nombra tres preocupaciones que todo pago necesita.

| Preocupación | Qué debe poder hacer el banco | Dónde se apoya |
| --- | --- | --- |
| Límite | Rechazar una orden que supera la regla. | Payment Order, antes de reservar. |
| Fraude | Detener o revisar una orden sospechosa. | Un dominio de evaluación, fuera del detalle de este caso. |
| Rastro | Explicar sujeto, orden, clave y asiento. | Canal y core, cada uno con su hecho. |

Un límite que se aplica después del asiento llega tarde. Un rastro que solo vive en la app no sirve a auditoría.

#### En el ejemplo del Banco Horizonte

La guía de banca valida y aplica límites en el servicio de transferencias. Este manual sitúa ese paso en la orden: la instrucción se acepta si el límite lo permite. El rastro une la clave del canal con la referencia del core.

#### Error frecuente

Pedir al canal un saldo oficial distinto del core para «facilitar» el control. El control lee al dueño.

## Ciclo de vida de la orden y de la posición

La orden y la posición tienen ciclos distintos. La reserva une ambos hechos. La revisión deja la reserva intacta.

### Estados de la orden

| Estado | Qué significa | Qué puede hacer el cliente |
| --- | --- | --- |
| Aceptada | La orden existe y tiene clave. | Consultar el estado. |
| Reservada | El core apartó fondos. | Esperar el envío. |
| Enviada | El riel recibió o se está reintentando. | Esperar el resultado. |
| Liquidada | El débito quedó confirmado. | Ver el movimiento. |
| Rechazada | El pago no siguió y la reserva se liberó. | Ver el rechazo. |
| En revisión | Los reintentos se agotaron. | Esperar a operaciones. |

### Estados de la posición

| Estado | Qué significa |
| --- | --- |
| Disponible | El saldo puede usarse. |
| Reservado | Una parte está apartada para una orden. |
| Contabilizado | El asiento ya escribió el movimiento. |

La transferencia interna puede pasar de disponible a contabilizado en una sola operación. El pago interbancario necesita el paso de reserva.

### Quién cambia cada estado

| Cambio | Dueño |
| --- | --- |
| Crear la orden | Payment Order en el canal. |
| Reservar o asentar | Position Keeping en el core. |
| Enviar al riel | Payment Rail, desde el canal. |
| Pasar a revisión | Payment Order, cuando la cola se agota. |
| Liberar o confirmar | Position Keeping, tras el resultado. |

Un estado de pantalla que no coincide con estos dueños informa mal.

<figure class="ciclo">
<img src="../diagramas/export/bian-ciclo-orden.svg" alt="Ciclo de vida de la orden y de la posición">
<figcaption>Figura 6. Ciclo de la orden y de la posición. La reserva une ambos hechos. La revisión deja la reserva intacta. Fuente editable: <code>diagramas/mermaid/bian/ciclo-orden.mmd</code>.</figcaption>
</figure>

## Los cuatro recorridos como escenarios

Cada escenario nombra resultado, dominios, hechos y cierre. Las secuencias de la guía de banca siguen siendo la vista de sistemas. Aquí la vista es de capacidades.

### Escenario · inicio de sesión

**Resultado.** El cliente tiene una sesión válida y el canal conoce las cuentas que puede usar.

**Disparador.** El cliente abre la app.

<figure class="ancha">
<img src="../diagramas/export/bian-login.svg" alt="Escenario de inicio de sesión">
<figcaption>Figura 7. Inicio de sesión. El IdP autentica. Customer Access Entitlement dice qué cuentas puede mover el cliente. Fuente editable: <code>diagramas/uml/bian-login.puml</code>.</figcaption>
</figure>

| Paso | Dominio o actor | Hecho |
| --- | --- | --- |
| 1 | App e IdP | El sujeto se autentica. |
| 2 | Canal | El token se valida. |
| 3 | Customer Access Entitlement | Se resuelven las cuentas habilitadas. |
| 4 | Current Account | Se reconoce cada cuenta. |
| 5 | App | La sesión queda abierta. |

**Cierre.** Sujeto válido y entitlement resuelto.

**Error frecuente.** Abrir la sesión solo con el token y dejar el entitlement para más tarde, cuando ya hay una orden en curso.

### Escenario · consulta de saldo

**Resultado.** El cliente ve un saldo marcado como informativo.

**Disparador.** El cliente pide el saldo de una cuenta habilitada.

<figure class="ancha">
<img src="../diagramas/export/bian-saldo.svg" alt="Escenario de consulta de saldo">
<figcaption>Figura 8. Consulta de saldo. La caché informa. El saldo oficial está en Position Keeping. Un débito no usa la caché. Fuente editable: <code>diagramas/uml/bian-saldo.puml</code>.</figcaption>
</figure>

| Paso | Dominio o actor | Hecho |
| --- | --- | --- |
| 1 | Canal | Comprueba sesión y entitlement. |
| 2 | Caché | Si el dato está vigente, informa. |
| 3 | Current Account | Si no, pide la lectura al core. |
| 4 | Position Keeping | Entrega la posición oficial. |
| 5 | Canal | Devuelve el saldo marcado. |

**Cierre.** Dato visible, con origen conocido.

**Error frecuente.** Autorizar un pago con el saldo de la caché.

### Escenario · transferencia interna

**Resultado.** El core contabiliza el débito y el crédito.

**Disparador.** El cliente ordena un movimiento entre cuentas del mismo banco.

<figure class="ancha">
<img src="../diagramas/export/bian-interna.svg" alt="Escenario de transferencia interna">
<figcaption>Figura 9. Transferencia interna. Payment Order guarda la instrucción. Position Keeping asienta débito y crédito juntos. Fuente editable: <code>diagramas/uml/bian-interna.puml</code>.</figcaption>
</figure>

| Paso | Dominio o actor | Hecho |
| --- | --- | --- |
| 1 | Payment Order Initiation | Recoge la intención. |
| 2 | Payment Order | Guarda la orden y la clave. |
| 3 | Payment Execution | Pide el cumplimiento interno. |
| 4 | Position Keeping | Asienta débito y crédito. |
| 5 | Payment Order | Guarda la referencia y cierra. |

**Cierre.** Asiento en el core y orden cerrada.

**Error frecuente.** Responder al cliente antes del asiento, o asentar dos veces si la clave cambia.

### Escenario · pago interbancario

**Resultado.** El pago queda liquidado, rechazado o en revisión, con la reserva coherente.

**Disparador.** El cliente ordena un pago a otro banco.

<figure class="ancha">
<img src="../diagramas/export/bian-pago.svg" alt="Escenario de pago interbancario">
<figcaption>Figura 10. Pago interbancario. La orden se acepta con reserva. La cámara liquida o rechaza. Si los reintentos se agotan, la reserva sigue intacta. Fuente editable: <code>diagramas/uml/bian-pago.puml</code>.</figcaption>
</figure>

| Paso | Dominio o actor | Hecho |
| --- | --- | --- |
| 1 | Payment Order | Guarda la orden. |
| 2 | Payment Execution | Pide la reserva. |
| 3 | Position Keeping | Aparta fondos. |
| 4 | Payment Order | Acepta e informa al cliente. |
| 5 | Payment Rail | Envía a la cámara con la misma clave. |
| 6 | Payment Settlement | Confirma el débito o libera. |
| 7 | Payment Order | Cierra o pasa a revisión. |

**Cierre.** Liquidado, rechazado o en revisión.

**Error frecuente.** Liberar la reserva porque la cola se agotó, o declarar liquidado un pago solo aceptado.

### Dueños en los cuatro escenarios

| Hecho | Login | Saldo | Interna | Interbancario |
| --- | --- | --- | --- | --- |
| Sujeto | IdP | IdP | IdP | IdP |
| Entitlement | Core | Core | Core | Core |
| Cuenta | Core | Core | Core | Core |
| Saldo oficial | — | Core | Core | Core |
| Orden | — | — | Canal | Canal |
| Reserva | — | — | — | Core |
| Asiento | — | — | Core | Core |
| Resultado del riel | — | — | — | Cámara |

Esta matriz es el control del recorte. Si una celda cambia de dueño, el escenario debe reescribirse.

## Mapeo a sistemas reales

Un service domain no es un sistema. El mapeo dice qué sistema cumple hoy cada capacidad y qué sistema guarda cada hecho.

### Mapa del caso

| Capacidad | Sistema que la cumple | Hecho que guarda |
| --- | --- | --- |
| Autenticación | IdP | Sesión y token. |
| Customer Access Entitlement | Core | Cuentas habilitadas. |
| Current Account | Core | La cuenta. |
| Proyección de cuenta | Canal | Cuenta vista enmascarada. |
| Payment Order | Canal | La orden y la clave. |
| Payment Execution | Canal, core y cámara | Cumplimiento y reintentos. |
| Position Keeping | Core | Reserva y asiento. |
| Payment Rail | Adaptador y cámara | Envío y acuse. |
| Caché de saldo | Canal | Saldo informativo. |

### Qué no es un service domain

| Pieza | Qué es | Por qué no es un dominio |
| --- | --- | --- |
| App móvil | Experiencia. | Recoge y presenta. |
| API Gateway | Borde técnico. | Valida el token y enruta. |
| Cola | Transporte. | Entrega el pendiente. |
| Caché | Proyección temporal. | Informa; el dueño es el core. |
| IdP | Sistema de identidad. | Autentica; el entitlement es otra capacidad. |
| Cámara | Riel externo. | Colabora; el banco gobierna su lado. |
| Pipeline | Entrega de software. | Publica una imagen; no mueve el libro. |

Nombrar estas piezas como service domains infla el paisaje y esconde al dueño del hecho.

### Un dominio, varios sistemas

Payment Execution, en la guía de banca, se reparte entre canal, core y cámara. Eso es un mapeo válido si cada hecho sigue teniendo un dueño: la orden en el canal, la reserva en el core, el acuse en el riel.

Un dominio partido sin dueños claros es otra cosa: dos sistemas escriben el mismo estado y nadie sabe cuál vale.

### Varios dominios, un sistema

El core puede cumplir Current Account, Position Keeping y el entitlement. Eso también es habitual. El mapa debe decirlo. Un diagrama que dibuja un solo «core» sin capacidades impide ver qué contrato se está usando.

### Sistemas que el recorte reutiliza

| Sistema | Se reutiliza | No se reescribe en este trabajo |
| --- | --- | --- |
| Core | Sí. Sigue como registro. | El libro mayor. |
| IdP | Sí. Sigue autenticando. | El producto de identidad. |
| Cámara | Sí. Sigue como riel. | El riel del país. |
| Canales actuales | Como baseline. | Su rediseño completo. |

El canal nuevo se construye. El registro se gobierna.

## Contratos del recorte

Los contratos siguientes son didácticos. Muestran la semántica. El banco define el formato.

### Consulta de saldo

| Campo | Valor |
| --- | --- |
| Dominio | Current Account |
| Operación | Consultar posición |
| Entrada | Sujeto y cuenta habilitada |
| Salida | Saldo, moneda, momento, origen |
| Error | Sin entitlement, core no disponible |
| Regla | La caché informa; el débito no la usa |

### Alta de orden

| Campo | Valor |
| --- | --- |
| Dominio | Payment Order |
| Operación | Iniciar |
| Entrada | Origen, destino, monto, clave |
| Salida | Orden aceptada o resultado ya guardado |
| Error | Límite, entitlement, datos incompletos |
| Regla | La misma clave devuelve la misma orden |

### Reserva y asiento

| Campo | Valor |
| --- | --- |
| Dominio | Position Keeping |
| Operación | Reservar, asentar, liberar, confirmar |
| Entrada | Cuenta, monto, clave de negocio |
| Salida | Referencia de reserva o de asiento |
| Error | Fondos insuficientes, clave ya usada |
| Regla | El core escribe; el canal guarda la referencia |

### Envío al riel

| Campo | Valor |
| --- | --- |
| Dominio | Payment Rail |
| Operación | Enviar |
| Entrada | Orden, clave, destino |
| Salida | Acuse o ausencia de acuse |
| Error | Riel no disponible |
| Regla | El reintento usa la misma clave |

Un contrato que omita la clave, el dueño o el error deja el escenario sin cierre.

## Relación con TOGAF, 4+1 y la guía de banca

Las cuatro piezas de este repositorio responden preguntas distintas. Usarlas juntas evita un diagrama sin dueño o un paisaje sin gobierno.

<figure>
<img src="../diagramas/export/bian-togaf.svg" alt="Relación entre BIAN, TOGAF, la guía de banca y 4+1">
<figcaption>Figura 11. BIAN y TOGAF responden preguntas distintas. La guía de banca construye el canal. 4+1 explica esa solución a cada interesado. Fuente editable: <code>diagramas/uml/bian-togaf.puml</code>.</figcaption>
</figure>

| Pregunta | BIAN | TOGAF | Guía de banca | 4+1 |
| --- | --- | --- | --- | --- |
| Qué capacidad nombro | Service domain. | Fase B y capacidades. | Service domains del caso. | Vista lógica. |
| Quién gobierna el cambio | Fuera del paisaje. | ADM, Board y fase G. | Conformidad de la solución. | Fuera del modelo. |
| Dónde corre | Mapeo a sistemas. | Fase D. | AWS, enlace y core. | Vista física. |
| Qué ve el cliente | Escenario. | Escenario de negocio. | Recorridos. | Escenarios. |

Un recorrido práctico usa las piezas en este orden: TOGAF para alcance y gobierno; BIAN para nombrar capacidades y dueños; la guía de banca para la solución; 4+1 para explicar esa solución. Invertir el orden produce nombres de producto sin capacidad, o capacidades sin sistema.

### BIAN en la fase preliminar y en la fase B

El manual TOGAF cita BIAN como marco externo que el banco ya reconoce. En la preliminar, BIAN aporta vocabulario. En la fase B, aporta capacidades y escenarios. El continuum externo no sustituye la baseline: BIAN ayuda a nombrar; el core real dice qué contrato existe hoy.

### BIAN y 4+1

La vista lógica de 4+1 puede usar los mismos nombres de dominio. La vista de proceso muestra el tiempo de la orden. La vista física muestra AWS y el centro de datos. Ninguna de esas vistas, sola, asigna el dueño del asiento. El mapa de dueños de este manual cierra esa pregunta.

### BIAN y la capa multiagente

La guía de banca añade una capa que compone los mismos service domains. El agente de saldo llama a la API de saldo. El agente de pagos deja el Payment Order en la API de órdenes. El asiento sigue en Position Keeping. BIAN no cambia porque cambie quien pulsa el botón o quien interpreta la frase.

## Un recorte completo

Esta sección recorre el canal de punta a punta con piezas que un equipo podría leer en una sesión de arquitectura. No repite las fichas. Añade el hilo.

### Encargo

«Nombrar las capacidades del canal de consulta y pagos, asignar dueño a cada hecho y dejar fuera la migración del libro, el rediseño del IdP y el de la cámara.»

### Alcance del recorte

| Entra | Queda fuera |
| --- | --- |
| Login, saldo, transferencia interna, pago interbancario. | Tarjetas, créditos, seguros. |
| Dueños de cuenta, orden, reserva y asiento. | Migración del libro. |
| Riel como colaborador. | Rediseño de la cámara. |
| Correspondencia 14.0 de pagos. | Catálogo completo de BIAN. |

### Principios de trabajo

1. Cada hecho tiene un dueño.
2. El core es el sistema de registro del saldo y del asiento.
3. El canal guarda la orden y una proyección enmascarada.
4. Toda orden lleva una clave de idempotencia.
5. El pago interbancario cierra en liquidado, rechazado o revisión.
6. Un nombre de BIAN no obliga a un microservicio.

### Baseline del recorte

El banco ya opera el core, el IdP y canales actuales. El cliente digital, cuando existe, no recorre un canal unificado con las mismas reglas. El saldo oficial está en el core. Falta un canal que guarde la orden, respete la clave y deje el asiento donde está.

### Target del recorte

El cliente se autentica, consulta, transfiere y paga a otro banco. Cada capacidad del alcance tiene nombre y dueño. El canal vive en AWS. El core sigue en el centro de datos. La cámara sigue como riel. Un pago aceptado termina liquidado, rechazado o en revisión, con rastro.

### Gaps del recorte

| Gap | Capacidad que falta |
| --- | --- |
| Identidad federada en el canal | Abrir sesión con token válido. |
| Entitlement explícito | Saber qué cuentas puede mover el sujeto. |
| Orden idempotente | Guardar Payment Order con clave. |
| Lectura gobernada del saldo | Consultar Current Account sin segundo libro. |
| Reserva y riel | Cumplir el pago interbancario con revisión. |
| Rastro unido | Unir sujeto, orden, clave y asiento. |

El gap nombra una capacidad. El producto se elige después.

### Decisiones de dueño

| Hecho | Dueño | Copia |
| --- | --- | --- |
| Cuenta | Core | Proyección enmascarada en el canal. |
| Saldo oficial | Core | Caché informativa. |
| Orden | Canal | Consulta de estado. |
| Reserva y asiento | Core | Referencia en el canal. |
| Resultado del riel | Cámara, interpretado por el banco | Estado de la orden. |

### Transiciones didácticas

1. **Sesión y consulta.** Login, entitlement y saldo informativo. El core sigue como registro.
2. **Transferencia interna.** Orden con clave y asiento síncrono.
3. **Pago interbancario.** Reserva, cola, riel, cierre o revisión.

Cada transición deja un incremento operable. Publicar el canal no mueve el libro.

### Criterio de rechazo

Una entrega se rechaza si:

- el canal escribe un saldo oficial;
- una orden puede duplicarse al reintentar;
- un débito usa la caché;
- un pago interbancario se declara hecho al aceptarse;
- una revisión libera la reserva sin resultado;
- el número de cuenta viaja sin máscara.

Estos criterios convierten las reglas de dinero en gobierno.

### Sesión de ejemplo

Arquitectura presenta el recorte. Retail confirma los cuatro recorridos. El core acepta seguir como registro. Riesgo pide ver el estado «en revisión». Operaciones pide la misma clave en cada reintento. El Board acepta el target y deja fuera la migración del libro.

**Fragmento del acta.** «El canal guarda Payment Order. Position Keeping permanece en el core. Payment Execution, o Payment Settlement en la lectura 14.0, cierra el pago. La cámara es el riel.»

### Qué se guarda al cerrar el recorte

- Alcance y fuera de alcance.
- Fichas de los dominios usados.
- Matriz de dueños.
- Escenarios de los cuatro recorridos.
- Contratos didácticos.
- Correspondencia con la guía de banca y con 14.0.
- Criterio de rechazo.
- Decisiones de la sesión.

El repositorio guarda decisiones. Un dibujo sin dueño no basta.

## Cómo trabajar un service domain nuevo

Cuando el recorte necesita una capacidad que aún no tiene ficha, el equipo puede seguir estos pasos.

1. Escribir el hecho en una frase.
2. Comprobar que ningún dominio del recorte ya lo gobierna.
3. Nombrar el control record y sus estados.
4. Nombrar las operaciones mínimas.
5. Nombrar las conexiones con otros dominios.
6. Asignar el sistema dueño.
7. Añadir el dominio a los escenarios que lo usan.
8. Escribir el error frecuente.

Si el hecho ya tiene dueño, se reutiliza el dominio. Crear un dominio nuevo para una pantalla duplica el paisaje.

### Ejemplo: consentimiento antes de un beneficiario nuevo

Hecho: el cliente aceptó pagar a ese destino. Dueño posible: Customer Consent. El alta del destino puede vivir en Payee Management. La orden sigue en Payment Order. Tres hechos, tres dueños. Una sola pantalla puede recogerlos. La pantalla no se convierte en el dueño.

## Lectura de un incidente con BIAN

Un incidente se lee mejor si se nombra el hecho y el dueño.

| Síntoma | Pregunta BIAN | Dónde mirar |
| --- | --- | --- |
| El cliente ve un saldo distinto al del core | ¿Quién es dueño de la posición? | Position Keeping y la caché. |
| Un pago se duplicó | ¿La clave se conservó? | Payment Order y el contrato del core. |
| Un pago aceptado no cierra | ¿En qué estado está la orden y la reserva? | Orden, cola, riel y Position Keeping. |
| Un cliente mueve una cuenta ajena | ¿Se comprobó el entitlement? | Customer Access Entitlement. |
| Operaciones no ve la revisión | ¿El estado de la orden es consultable? | Payment Order. |

El incidente no se cierra cambiando la pantalla si el dueño del hecho sigue escribiendo mal.

## Antipatrones

| Antipatrón | Qué provoca | Corrección |
| --- | --- | --- |
| Un microservicio por service domain, sin mirar el hecho | El paisaje se copia en el despliegue. | Mapear dueños; un sistema puede cumplir varios dominios. |
| Un service domain por pantalla | El paisaje se llena de experiencia. | Nombrar el hecho, no el botón. |
| El canal escribe el saldo oficial | Aparece un segundo libro. | Dejar Position Keeping en el core. |
| El token sustituye al entitlement | Un sujeto válido mueve cuentas que no le corresponden. | Separar identidad y entitlement. |
| La caché autoriza un débito | Se paga con un dato caducado. | El débito lee al core. |
| Reintento con clave nueva | Se duplica la orden o el asiento. | Conservar la clave de negocio. |
| Pago aceptado informado como hecho | El cliente y el libro discrepan. | Cerrar en liquidado, rechazado o revisión. |
| Revisión que libera la reserva | El dinero vuelve y el riel aún puede liquidar. | Dejar la reserva intacta. |
| Cámara dibujada como dominio interno | El banco asume un riel que no gobierna. | Tratar el riel como colaborador. |
| Copiar el catálogo oficial al proyecto | El recorte se vuelve ilegible. | Nombrar solo los dominios del alcance. |
| Ignorar la correspondencia 14.0 | Las guías y un diseño nuevo hablan idiomas distintos. | Conservar la tabla de nombres. |
| Escenario sin cierre | Nadie sabe cuándo termina el pago. | Declarar liquidado, rechazado o revisión. |
| Contrato sin dueño | Cualquier sistema puede escribir el hecho. | Poner el dueño en el contrato. |
| Capa multiagente con otro camino al core | El asiento escapa al canal gobernado. | Las mismas APIs y los mismos dueños. |
| Nombre BIAN sin baseline del banco | Se diseña un core imaginario. | Mapear al sistema real. |

## Checklist

- [ ] Alcance y fuera de alcance, escritos.
- [ ] Versión de BIAN citada: Service Landscape 14.0.
- [ ] Correspondencia con los nombres de la guía de banca.
- [ ] Cada hecho del recorte tiene un dueño.
- [ ] Current Account y Position Keeping permanecen en el core.
- [ ] Payment Order, o su lectura 14.0, permanece en el canal.
- [ ] Customer Access Entitlement se distingue del IdP.
- [ ] Los cuatro recorridos tienen escenario y cierre.
- [ ] La matriz de dueños cubre login, saldo y los dos pagos.
- [ ] Toda orden lleva clave de idempotencia.
- [ ] El saldo en caché informa y no autoriza un débito.
- [ ] El pago interbancario nombra reserva, riel, reintentos y revisión.
- [ ] La revisión deja la reserva intacta.
- [ ] El número de cuenta va enmascarado.
- [ ] Los contratos nombran dominio, operación, error y dueño.
- [ ] El riel se trata como colaborador externo.
- [ ] La capa multiagente usa las mismas APIs.
- [ ] TOGAF gobierna el cambio; BIAN nombra la capacidad.
- [ ] El repositorio guarda fichas, escenarios, dueños y decisiones.
- [ ] El criterio de rechazo está escrito.
- [ ] Un diseño nuevo consulta los sucesores de 14.0.
- [ ] El catálogo oficial no se copia al documento del proyecto.
- [ ] Cada ficha cierra con el ejemplo del Banco Horizonte y el error frecuente.
- [ ] Publicar el canal deja el libro mayor en su sitio.

## Glosario

| Término | En este documento |
| --- | --- |
| BIAN | Banking Industry Architecture Network. Marco de referencia para la arquitectura bancaria. |
| Service Landscape | Mapa de referencia que agrupa los service domains. |
| Service domain | Capacidad de negocio con una responsabilidad y un dueño. |
| Business area | Agrupación amplia del paisaje. |
| Business domain | Agrupación intermedia de service domains. |
| Control record | Hecho que un service domain gobierna durante su vida. |
| Behavior qualifier | Aspecto de un control record. |
| Service operation | Acción sobre el control record. |
| Functional pattern | Patrón de comportamiento del dominio. |
| Generic artifact | Tipo de hecho que el patrón gobierna. |
| Business scenario | Colaboración de varios dominios para un resultado. |
| Wireframe | Escenario de referencia que el banco adapta. |
| Business Object Model | Vocabulario de objetos de negocio de BIAN. |
| Semantic API | Contrato de referencia para ofrecer un service domain. |
| Service connection | Relación por la que un dominio usa a otro. |
| Current Account | Cuenta a la vista. El canal la proyecta. El saldo oficial está en el core. |
| Position Keeping | Registro de posiciones y asientos en el core. |
| Payment Order | Instrucción de pago que guarda el canal. En 14.0, ciclo Obsolete con sucesor anunciado. |
| Payment Execution | Cumplimiento del pago. En 14.0, ciclo Obsolete con sucesor anunciado. |
| Payment Order Initiation | Arranque de la instrucción, en la lectura 14.0. |
| Payment Confirmation | Confirmación de la orden, sucesor anunciado en 14.0. |
| Payment Settlement | Liquidación del pago, sucesor anunciado en 14.0. |
| Payment Orchestration | Coordinación de los pasos del pago. |
| Payment Rail | Uso del riel: envío, acuse y resultado. |
| Customer Access Entitlement | Qué cuentas puede usar el cliente autenticado. |
| Customer Consent | Consentimiento del cliente para un uso concreto. |
| Payee Management | Gobierno del beneficiario. |
| Party Reference Data Directory | Referencia maestra de la parte. |
| Canal | Sistema que atiende al cliente. Guarda la orden. |
| Core | Sistema de registro. Escribe reserva y asiento. |
| Cámara | Riel interbancario del caso. |
| IdP | Sistema que autentica y emite el token. |
| Idempotencia | Repetir la misma clave no duplica el efecto. |
| Reserva | Fondos apartados hasta el resultado del pago interbancario. |
| Revisión | Estado de la orden cuando se agotan los reintentos. La reserva sigue en el core. |
| Segundo libro | Saldo o asiento oficial fuera del sistema de registro. |
| Proyección | Copia informativa de un hecho. No sustituye al dueño. |
| Recorte | Parte del paisaje que un trabajo necesita. |
| Obsolete | Ciclo de un service domain en 14.0 que avisa de una reordenación. |
| ISO 20022 | Vocabulario de mensajes de pago. Complementa a BIAN. |
| Sistema de registro | Sistema dueño del dato. Aquí, el core para el saldo y el asiento. |
| Capa de experiencia | App, BFF o agente que recoge el recorrido. |
| Dueño | Quien puede cambiar el hecho. |
| Baseline | Lo que el banco puede hacer hoy. |
| Target | Lo que debe poder hacer al cerrar el recorte. |
| Gap | Capacidad que falta entre baseline y target. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

```bash
bash scripts/build-bian-pdf.sh
```

El script regenera los SVG de PlantUML y de Mermaid, y luego `docs/bian.pdf`.

:::
