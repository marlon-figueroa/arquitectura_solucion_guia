---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Arquitectura de solución</p>
<p class="portada-titulo">Guía de arquitectura<br>de solución para<br>banca digital</p>
<p class="portada-caso">Caso didáctico · Banco Horizonte</p>
<div class="portada-capas">
<p><span>Canal</span>En AWS</p>
<p><span>Enlace</span>Privado</p>
<p><span>Core</span>Centro de datos</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Canal de consulta y pagos en AWS, con el core y el libro mayor en el centro de datos. El caso recorre el inicio de sesión, la consulta de saldo, la transferencia interna y el pago interbancario.</p>
<ul class="portada-lista">
<li>Descripción, ventajas y desventajas</li>
<li>Prácticas de la industria bancaria</li>
<li>Diagramas UML 2.5 y topología de red</li>
<li>Capa multiagente sobre los mismos dominios</li>
</ul>
<p class="portada-nota">Ejemplo didáctico. Banco Horizonte no es una institución real.</p>
</div>
</section>

# Guía de arquitectura de solución para banca digital

*Caso didáctico Banco Horizonte.*

Esta guía enseña cómo describir una arquitectura de solución bancaria con un solo caso, leído de lo general a lo particular. El caso es **Banco Horizonte**, un banco ficticio. El cliente inicia sesión, consulta su saldo, transfiere entre cuentas del mismo banco y ordena un pago a otro banco. El canal y las APIs viven en AWS. El core y el libro mayor siguen en el centro de datos del banco y son el sistema de registro.

La cámara que aparece en los diagramas es un riel interbancario genérico. En un banco real se sustituye por el riel del país. Los diagramas usan notación UML 2.5 simplificada, salvo la vista de contexto y la topología de red. La topología está dibujada en draw.io con iconos AWS4 y de red.

## Cómo usar esta guía

Conviene leerla en este orden:

1. El caso y las reglas de dinero.
2. La descripción de la solución y las decisiones, con sus ventajas y desventajas.
3. Las prácticas de la industria, atadas a este caso.
4. La capa multiagente, que compone los mismos service domains sin escribir el libro.
5. Los diagramas, del contexto a la red.
6. El hilo de trazabilidad del pago interbancario, para ver la misma orden en cada vista.

Cada diagrama responde una pregunta distinta. El de contexto dice quién habla con quién, incluido quién publica el canal y qué service domain cumple el core. El de casos de uso dice qué puede hacer el cliente. El de componentes dice cómo se reparte el canal y qué imagen lo despliega. El de bajo nivel abre el servicio de transferencias. El de clases fija el vocabulario de la orden. Las secuencias muestran el tiempo de una orden. Los estados muestran la vida de la orden. El despliegue muestra dónde corre cada artefacto y por qué pipeline llegó. La topología muestra por dónde viaja el tráfico y por dónde entra la imagen. El de la capa multiagente muestra quién compone el recorrido y quién sigue dueño del dinero.

## Alcance del ejemplo

Banco Horizonte no es un banco real y esta guía no sustituye el diseño de un programa en producción. Un proyecto real reemplaza la cámara genérica por el riel del país, usa el inventario de sistemas del banco y pasa por su proceso de riesgo y cumplimiento. Los objetivos de recuperación que aparecen más adelante son metas de ejemplo de este caso, no una norma del sector.

Los nombres BIAN, PCI-DSS e ISO 27001 se citan como marcos de referencia. El texto no reproduce su contenido. El caso no procesa número de tarjeta, banda ni código de seguridad.

## Qué es una arquitectura de solución

Una arquitectura de solución describe cómo un conjunto de sistemas resuelve un problema concreto: qué capacidades entran, qué queda fuera, qué sistema es dueño de cada dato y qué pasa cuando un colaborador falla. En un banco suele situarse entre dos mapas más amplios o más estrechos:

- La arquitectura de empresa recorre el banco entero: canales, core, pagos, riesgo, datos y las capacidades que los relacionan. BIAN es un mapa de referencia de ese nivel. Este caso usa los service domains Current Account y Position Keeping en el core, Payment Order en el canal, y Payment Execution repartida entre el canal, el core y la cámara. Customer Access Entitlement dice qué cuentas puede mover el cliente ya autenticado. La sección de arquitectura multiagente los combina sin copiar el libro.
- La arquitectura de software baja al interior de un servicio: módulos, contratos y código. El diagrama de bajo nivel se asoma a ese nivel y se detiene antes del diseño de clases de implementación.

La solución de este caso es el canal digital de consulta y pagos, con el core como sistema de registro. El canal acepta la intención del cliente y guarda el estado de la orden. El asiento contable lo escribe el core.

## Caso Banco Horizonte

### Actores

| Actor | Papel en el caso |
| --- | --- |
| Cliente | Persona que usa la app. Consulta saldo y ordena pagos de sus cuentas. |
| App móvil | Canal. Presenta el saldo y envía las órdenes. No calcula el libro. |
| IdP del banco | Identidad. Autentica al cliente y emite el token OIDC. |
| Core bancario | Sistema de registro. Reserva, contabiliza y libera fondos. |
| Cámara | Riel interbancario. Acusa, liquida o rechaza el pago a otro banco. |

### Flujos

1. **Inicio de sesión.** La app lleva al cliente al IdP. El IdP pide un segundo factor y emite un token. API Gateway comprueba firma, emisor, audiencia y vigencia. El servicio recibe el sujeto y la cuenta; no guarda la contraseña.
2. **Consulta de saldo.** El servicio mira una caché de vida corta. Si el dato sigue vigente, lo devuelve marcado como informativo. Si no, pregunta al core y guarda la respuesta unos segundos. Un débito nunca usa esa caché.
3. **Transferencia interna.** El cliente mueve dinero entre cuentas del mismo banco. El canal valida y llama al core. El core contabiliza el débito y el crédito en la misma operación. La respuesta al cliente espera ese resultado, con un tiempo de espera acotado.
4. **Pago interbancario.** El canal valida, pide al core que reserve los fondos y guarda la orden junto con el pendiente. Responde al cliente que la orden fue aceptada. Una cola entrega ese pendiente al adaptador. Si la cámara no acusa, el mensaje vuelve a la cola y se reintenta con la misma clave. Si los intentos se agotan, el mensaje queda apartado y la orden pasa a revisión: la reserva sigue en el core y nadie contabiliza un segundo cargo. El resultado posterior confirma el débito o libera la reserva.

### Reglas de dinero

- El canal no escribe el libro mayor. Guarda la orden, la clave de idempotencia y la referencia al asiento que devuelve el core.
- Toda orden lleva una clave de idempotencia. Si la misma clave vuelve, el canal repite la respuesta ya guardada y el core recibe la misma clave de negocio, de modo que un reintento no contabiliza dos veces.
- El saldo en caché informa. No autoriza un débito.
- La transferencia interna termina cuando el core contabiliza. El pago interbancario termina cuando la cámara liquida o rechaza.
- El número de cuenta que el canal muestra o guarda va enmascarado.

## Descripción de la solución

El recorrido del cliente entra por el borde de AWS, pasa por los servicios del canal y sale hacia el centro de datos o hacia la cámara.

**Capas.** BIAN separa experiencia, negocio y datos. La experiencia es la app y el canal: recogen el recorrido y eligen qué capacidad llamar. El negocio de este caso son la cuenta (Current Account), la instrucción de pago (Payment Order), la ejecución (Payment Execution) y el registro de posiciones donde queda el asiento (Position Keeping). Los datos contables siguen en el core. El canal guarda la orden y una proyección enmascarada de la cuenta; no guarda un segundo libro. La consulta de saldo es una lectura de Current Account. El servicio de transferencias guarda el Payment Order. El core cumple Position Keeping y la parte contable de Payment Execution.

**Borde.** La arquitectura edge queda fuera de la región. La app resuelve el nombre en Route 53 y ese nombre apunta a CloudFront. CloudFront termina TLS en un punto de presencia. AWS Shield cubre ese borde si llega un volumen de denegación de servicio. AWS WAF inspecciona la petición y solo entonces llama al origen. El origen es API Gateway, ya dentro de la región: valida el token y entrega la llamada al canal. No hay camino público hasta las tareas, la caché ni el core.

**Canal.** Tres piezas corren en ECS Fargate. El BFF móvil adapta la app. La consulta de saldo lee la caché o el core. El servicio de transferencias valida, aplica límites, pide la reserva o el asiento y, en el pago interbancario, deja el envío en un outbox que se publica en una cola. El almacén de órdenes guarda el estado y la clave de idempotencia. ElastiCache guarda el saldo informativo.

**Entrega.** El cambio del canal entra a un repositorio, pasa pruebas y, si pasa, queda como imagen en un registro. Esa imagen se despliega en las tareas de Fargate, en las dos zonas. La app sale del mismo pipeline como paquete hacia el teléfono y solo habla con la API ya publicada. La imagen no lleva secretos. El pipeline no despliega el core, el libro ni el IdP. Volver a la imagen anterior deja la cola, las órdenes y la clave donde estaban: no revierte un asiento.

**Identidad y core.** El IdP está en la zona interna del banco. El core y el libro mayor también. El tráfico de saldo, reserva y asiento viaja por un enlace privado. Direct Connect es el camino principal y una VPN sitio a sitio es el respaldo. Las credenciales de los adaptadores salen de Secrets Manager en tiempo de ejecución, con un rol de la tarea, y no van en la imagen.

**Síncrono y asíncrono.** La consulta de saldo y la transferencia interna esperan la respuesta del core en la misma llamada, con un tiempo de espera acotado. El pago a otro banco no espera a la cámara: se acepta cuando la reserva y el pendiente ya están guardados.

**Cámara y cola.** El outbox y la orden se escriben juntos. Un relevo publica el pendiente en una cola. El adaptador lo toma, llama a la cámara con la misma clave de negocio y borra el mensaje solo después del acuse. Si no hay acuse, el mensaje reaparece y se reintenta. En este ejemplo hay cinco intentos. Al agotarlos, el mensaje pasa a una cola de mensajes agotados y la orden queda en revisión, con la reserva intacta. El core confirma el débito o libera la reserva cuando llega el resultado.

**Alta disponibilidad.** El canal corre en dos zonas de disponibilidad. Hay al menos dos tareas de Fargate, la caché tiene una réplica en la otra zona y el almacén de órdenes es Multi-AZ. La cola también está repartida en las zonas de la región. Caer una zona no exige reconstruir el libro ni repetir un cargo.

**Continuidad.** Perder el enlace principal no corta el camino al core: la VPN de respaldo ocupa su lugar. Perder el proceso que envía no pierde la orden: el pendiente sigue en el outbox y el mensaje sigue en la cola, que en este ejemplo lo conserva cuatro días. Este caso no dibuja una segunda región de AWS. El plan de recuperación del core lo sigue fijando el centro de datos.

**Observabilidad.** Cada llamada lleva un identificador de correlación. El registro de auditoría anota quién, qué, cuándo, la clave de idempotencia y el identificador de asiento. Ese registro explica la operación. El libro mayor sigue siendo la prueba contable.

### Dentro del servicio de transferencias

La API de órdenes recibe el pedido ya autenticado. Validación revisa cuenta, monto, moneda y beneficiario. Límites aplica el tope que el banco definió para ese cliente. Reserva de fondos pide al adaptador de core la reserva o el asiento, en llamada síncrona, y guarda la orden junto con la clave. En el pago a otro banco, la misma reserva deja una fila pendiente en el outbox y esa fila se publica en la cola. El adaptador de cámara consume la cola, habla con la cámara y devuelve el resultado al core y a la orden. La cola de mensajes agotados aparta lo que no pudo entregarse.

## Ventajas y desventajas

Cada decisión de abajo está tomada para este caso. La columna de riesgo dice qué hay que vigilar si se adopta.

### Canal en AWS y core en el centro de datos {.unlisted}

| | |
| --- | --- |
| Ventaja | El canal escala y se despliega sin mover el libro mayor. Los datos contables permanecen donde el banco ya los opera. |
| Desventaja | Cada saldo y cada asiento cruzan un enlace. La latencia y la disponibilidad del canal dependen de ese enlace y del core. |
| Riesgo | Un equipo puede empezar a tratar la nube como sistema de registro y duplicar saldos "oficiales". |
| Cuándo conviene | El core ya existe on-premise y el banco quiere un canal nuevo sin una migración del libro. |

### El core es el sistema de registro {.unlisted}

| | |
| --- | --- |
| Ventaja | Hay un solo lugar que contabiliza. El canal puede rehacerse sin reconstruir la historia contable. |
| Desventaja | El canal no puede completar un débito si el core no responde. La experiencia espera, o la orden queda pendiente a propósito. |
| Riesgo | Un adaptador que reintenta sin clave de negocio produce un doble cargo. |
| Cuándo conviene | Siempre que el dinero se mueva. El canal orquesta; el core contabiliza. |

### Saldo y transferencia interna en llamada síncrona {.unlisted}

| | |
| --- | --- |
| Ventaja | El cliente ve el resultado en la misma interacción. La transferencia interna no queda a medias en el teléfono. |
| Desventaja | El tiempo de respuesta tiene techo: el del core más el del enlace. Un core lento se siente en la app. |
| Riesgo | Un tiempo de espera mal cerrado, seguido de un reintento ciego, puede chocar con un asiento que sí se hizo. La clave de idempotencia existe para ese choque. |
| Cuándo conviene | Cuando el core responde dentro del tiempo que el canal publica y la operación cabe en una sola transacción contable. En el ejemplo, la consulta de saldo espera hasta 2 segundos y la transferencia interna hasta 3. |

### Pago interbancario asíncrono, con outbox {.unlisted}

| | |
| --- | --- |
| Ventaja | La cámara puede tardar, rechazar o repetir el acuse sin dejar al cliente colgado de esa espera. La orden y el pendiente se guardan juntos, así que un fallo del proceso no pierde el envío. |
| Desventaja | El cliente recibe un "aceptada", no un "liquidada". Hace falta estado, aviso posterior y operación que vigile lo que no llega. |
| Riesgo | Un relevo que envía al menos una vez, sin idempotencia en el adaptador y en el core, duplica la orden hacia la cámara. |
| Cuándo conviene | Cuando el resultado depende de un tercero cuyo reloj no controla el banco. |

### Cola para reintentar el envío {.unlisted}

| | |
| --- | --- |
| Ventaja | El reintento lo hace la cola, no el teléfono. El mensaje se borra solo tras el acuse, y la misma clave impide un segundo envío contable. |
| Desventaja | Hay que vigilar la cola de mensajes agotados. Un pendiente apartado no se liquida solo. |
| Riesgo | Borrar el mensaje antes del acuse, o reintentar con otra clave, pierde el envío o lo duplica. |
| Cuándo conviene | Cuando el destino puede no responder y el banco ya guardó la orden y la reserva. En el ejemplo, cinco intentos y luego revisión. |

### Dos zonas y enlace de respaldo {.unlisted}

| | |
| --- | --- |
| Ventaja | La caída de una zona o del enlace principal no detiene el canal ni obliga a rehacer el libro. |
| Desventaja | Hay más piezas que un solo servidor: tareas en dos zonas, réplica de caché, órdenes en Multi-AZ y una VPN que hay que probar. |
| Riesgo | Tratar la réplica de la caché como saldo oficial, o no ensayar la VPN, deja el dibujo de continuidad sin efecto. |
| Cuándo conviene | Cuando el canal ya depende de un core remoto y el banco quiere seguir atendiendo si falla una zona o el enlace principal. |

### Caché de saldo de vida corta {.unlisted}

| | |
| --- | --- |
| Ventaja | La consulta frecuente no golpea al core en cada refresco de la app. |
| Desventaja | El número puede ir unos segundos detrás del libro. Hay que decirlo en la interfaz. |
| Riesgo | Usar la caché para autorizar un débito debita contra un saldo que ya no existe. |
| Cuándo conviene | Solo como lectura informativa, con un vencimiento corto. En el ejemplo el valor vive 15 segundos y se puede tirar entero: se vuelve a pedir al core. |

### ECS Fargate detrás del borde {.unlisted}

| | |
| --- | --- |
| Ventaja | El equipo despliega servicios con red, CPU y rol, sin administrar servidores. La arquitectura edge concentra el nombre, TLS, la protección de volumen y el filtro. API Gateway valida el token. |
| Desventaja | Hay más piezas que un único servidor de canal: distribución, firewall de aplicación, API, clúster y enlace. |
| Riesgo | Abrir una tarea a internet, o darle al BFF una ruta directa al libro, rompe la separación que el dibujo propone. |
| Cuándo conviene | Cuando el canal tiene varios servicios con tiempos de espera distintos y el banco quiere operar contenedores sin un plano de control propio. |

### Pipeline del canal {.unlisted}

| | |
| --- | --- |
| Ventaja | La versión que atiende clientes es la que pasó las pruebas y quedó identificada en el registro. Se puede volver a la imagen anterior sin reconstruir el libro. |
| Desventaja | Hay que cuidar el pipeline, las pruebas y el registro además del servicio en ejecución. |
| Riesgo | Desplegar a mano en una sola zona, o meter un secreto en la imagen, salta el camino del dibujo. Un despliegue no vacía la cola ni repite un cargo. |
| Cuándo conviene | Cuando el canal cambia seguido y el core sigue el proceso del centro de datos, no este pipeline. |

### OIDC contra el IdP del banco {.unlisted}

| | |
| --- | --- |
| Ventaja | La contraseña y el segundo factor se quedan en el IdP. El canal solo recibe un token de vida corta y API Gateway lo valida. |
| Desventaja | El inicio de sesión depende del IdP y del enlace privado. |
| Riesgo | Un token aceptado con el emisor o la audiencia equivocados abre el canal a identidades de otro sistema. |
| Cuándo conviene | Cuando el banco ya identifica a sus clientes y el canal nuevo debe reutilizar esa identidad. |

## Buenas prácticas de la industria

Las prácticas siguientes están contadas sobre este caso. Son criterios de arquitectura, no un procedimiento de implantación ni un dictamen de auditoría.

**Partida doble e inmutabilidad.** Una transferencia interna es un débito y un crédito en la misma operación del core. El pago interbancario primero reserva y después confirma o libera. El asiento no se edita: una corrección es otro asiento. El canal conserva el identificador que el core devuelve.

**Idempotencia.** La app envía una clave por orden. El canal guarda la clave y la respuesta durante 24 horas en este ejemplo. Un duplicado de la misma clave devuelve la misma respuesta. El core y el adaptador de cámara reconocen esa clave de negocio, porque el transporte puede entregar el mensaje más de una vez.

**Trazabilidad.** El identificador de correlación cruza la app, la API, el canal, el core y el adaptador. El registro de auditoría es de solo agregado. Anota al cliente, la orden, la clave, el resultado y el asiento. El registro explica; el libro prueba.

**Mínimo privilegio.** La consulta de saldo puede leer. El servicio de transferencias puede pedir un asiento. El adaptador de cámara puede enviar al riel. El BFF no llega a la base del libro ni a la cámara. Cada tarea usa su propio rol.

**Cifrado.** TLS en el teléfono y en las llamadas internas. mTLS en el enlace hacia el core. Cifrado en reposo en la caché, en el almacén de órdenes y en el libro. Las cuentas que salen del canal van enmascaradas.

**Secretos.** Las credenciales de los adaptadores viven en Secrets Manager. La imagen y el repositorio no las contienen. La tarea las lee al arrancar, con permiso explícito.

**Entrega.** Las pruebas corren antes de publicar. La imagen que llega a Fargate es la misma que pasó esas pruebas. El despliegue sustituye tareas en las dos zonas y deja la cola y las órdenes en su sitio. Revertir es desplegar la imagen previa del registro. Eso no libera una reserva ni escribe un asiento.

**Red separada.** Las tareas y la caché están en subredes privadas. El API entra por un enlace de VPC, no por una IP pública de la tarea. El core no se publica a internet. Direct Connect lleva el tráfico de negocio y la VPN cubre la caída de ese enlace. El egreso hacia la cámara sale por el firewall perimetral.

**Alcance de datos de tarjeta.** Este caso no toca PAN ni datos de banda. Si más adelante hubiera un flujo de tarjeta, ese flujo se segmenta aparte y se evalúa con PCI-DSS. Meter un PAN en el log de la orden ampliaría el alcance sin aportar al pago descrito aquí.

**Autenticación fuerte.** El IdP pide un segundo factor en el acceso. Un pago por encima del umbral que fije el banco pide una confirmación adicional. El umbral es una decisión del banco; la guía no fija un monto.

**Límites.** El componente de límites corre antes de la reserva. Un rechazo en ese punto no reserva fondos y no llama a la cámara.

**Resiliencia.** Cada llamada síncrona al core tiene tiempo de espera. El reintento de una orden, venga del cliente o de la cola, repite la misma clave. Si el core o la cámara dejan de responder, el canal abre el circuito y deja de enviarles carga nueva hasta que se recuperen. Lo ya aceptado sigue en el outbox y en la cola. No se inventa un segundo cargo.

**Alta disponibilidad y desastres.** Dos zonas sostienen las tareas, la réplica de la caché y las órdenes. La cola sobrevive a la caída de una de esas zonas. El enlace principal tiene una VPN de respaldo. La caché se puede perder entera. Una segunda región de AWS queda fuera de este ejemplo: el canal se recupera en la misma región y el core conserva el plan del centro de datos.

**Recuperación de ejemplo.** El canal de Banco Horizonte se plantea un RTO de 30 minutos: se puede volver a desplegar sin reconstruir el libro. El almacén de órdenes se plantea un RPO de cero para la operación ya respondida, porque el 202 sale después de guardar la orden y la reserva. La cola conserva el mensaje cuatro días en este ejemplo. La caché puede perderse entera. El RPO del core lo fija la operación del banco; el canal no lo reemplaza.

**Marcos de referencia.** BIAN nombra las capacidades de este caso y fija que cada una tiene un dueño. No se dibuja el mapa entero del banco ni se copia el texto del estándar. PCI-DSS importa cuando hay datos de tarjeta; este caso se mantiene fuera de ese alcance. ISO 27001 e ideas afines de control (acceso, registro, continuidad) sirven para conversar con seguridad y auditoría. Cumplir uno de esos marcos exige el sistema de gestión del banco, no un diagrama.

## Arquitectura multiagente

El canal ya compone el recorrido: saldo, transferencia interna o pago interbancario. Una capa multiagente hace esa composición en la experiencia. Interpreta el pedido del cliente y llama a las APIs que el canal ya expone. No abre otro camino al core y no escribe el libro. Los service domains son los mismos. Cambia quién elige la combinación, no quién contabiliza.

### Capas y service domains

La experiencia recoge el recorrido. Cada service domain es una capacidad de negocio con una sola responsabilidad. Los datos contables tienen un dueño. En Banco Horizonte la experiencia está en la app y en el canal, el negocio se reparte entre el canal y el core, y el libro está en el core.

| Recorrido | Experiencia | Service domain | Dónde se cumple aquí |
| --- | --- | --- | --- |
| Inicio de sesión | App, o el diálogo si habla con un agente | Customer Access Entitlement responde qué cuentas puede usar este cliente. El IdP autentica; no es el dominio de la cuenta. | El token sale del IdP. La cuenta la reconoce el core. |
| Consulta de saldo | BFF, o el agente de saldo | Current Account se lee. El saldo contable lo lleva Position Keeping. | API de saldo y caché informativa. El dato oficial está en el core. |
| Transferencia interna | BFF, o el agente de pagos | Payment Order guarda la instrucción. Payment Execution la cumple dentro del banco. Position Keeping registra el débito y el crédito juntos. | Servicio de transferencias y core, en la misma llamada. |
| Pago interbancario | BFF, o el agente de pagos | Payment Order queda en el canal. Payment Execution reserva, envía al riel y confirma. Position Keeping mantiene la reserva hasta el resultado. | Orden, outbox y cola en el canal. Asiento en el core. La cámara es el riel, no un dominio del banco. |

Que la banca sea componible, en este caso, quiere decir que el mismo dominio entra en más de un recorrido. Current Account se consulta sola o como cuenta de origen. Payment Order sirve para las dos órdenes. Lo que cambia es la combinación. El BFF la hace hoy. El orquestador de abajo la hace cuando el cliente habla en lugar de pulsar una pantalla. Las APIs de debajo no se duplican.

### Agentes de este caso

Cinco papeles. Cada uno tiene una lista cerrada de herramientas. Ninguno tiene consola, navegador ni la credencial con la que el canal llama al core.

| Agente | Hace | Puede llamar | No puede |
| --- | --- | --- | --- |
| Orquestador | Habla con el cliente y reparte el turno. | A los otros cuatro, y a la memoria de la conversación. | A la API de órdenes, al core o a la cámara. |
| Intención | Clasifica: saldo, transferencia interna, pago interbancario u otra cosa. | A ninguna API de dinero. | Inventar un producto que este caso no tiene. |
| Saldo | Pide el saldo y lo devuelve como informativo. | A la API de consulta de saldo. | A la API de órdenes, ni guardar esa cifra como saldo oficial. |
| Pagos | Arma la orden después de una confirmación. | A la API de órdenes, con una sola clave de idempotencia. | Llamar al core por otro sitio, o repetir la orden con otra clave. |
| Políticas | Explica topes y las reglas de dinero de esta guía. | Al texto de política del banco. | Aprobar un pago o leer el libro. |

### Cómo se recorre un pedido

1. El cliente ya inició sesión en el IdP. El orquestador recibe el sujeto del token y el texto del pedido. No recibe la contraseña.
2. El agente de intención clasifica. Si el pedido no es un saldo ni una de las dos órdenes, la respuesta es que este canal no lo hace.
3. Si es saldo, el agente de saldo llama a la API de consulta. La cifra vuelve marcada como informativa. La memoria puede recordar de qué cuenta se habló. No autoriza un débito.
4. Si es una transferencia o un pago, el agente de pagos repite monto, cuenta de origen y destino, y espera un sí del cliente. Por encima del umbral del banco pide además la confirmación que el canal ya exige.
5. Con ese sí, llama a la API de órdenes. La clave de idempotencia nace en esa llamada y se reutiliza si el cliente repite la frase o si la sesión se corta. La API valida, aplica límites y pide al core la reserva o el asiento.
6. El agente de políticas entra solo si el cliente pregunta un tope o una regla. Su texto no reserva fondos.
7. Las barreras del modelo impiden devolver un número de cuenta completo, inventar un saldo o dar por pagada una orden que la API no aceptó. Una política en la puerta de las herramientas impide que el agente de saldo llame a órdenes y que el de pagos llegue al core sin pasar por esa API.
8. El registro anota el agente, la herramienta, la clave y el identificador de orden, con el mismo identificador de correlación del canal. El libro mayor sigue siendo la prueba contable.

### Dónde corre

El bucle de cada agente corre en Amazon Bedrock AgentCore, en la misma región que el canal. Cada especialista es un bucle gestionado: modelo, instrucción y herramientas declaradas, sin un camino propio al centro de datos. Las APIs del canal se publican como herramientas por AgentCore Gateway, dentro de la VPC y detrás del mismo borde. La identidad usa el token del cliente, así la herramienta opera esa sesión y no una cuenta de servicio que vea todas las cuentas. La memoria es de la sesión, atada al cliente, y caduca. No es el almacén de órdenes.

El core, el IdP y la cámara no se despliegan ahí. La credencial del adaptador sigue en Secrets Manager, en la tarea que ya llama al core. El agente no la lee.

### Ventajas y desventajas

| | |
| --- | --- |
| Ventaja | El cliente puede pedir un saldo y un pago en una frase. El orquestador combina dominios que ya existen. Una capacidad nueva se agrega como herramienta, sin mover el libro. |
| Desventaja | Aparece un sistema que puede clasificar mal el pedido. Cada pago sigue necesitando confirmación y la API de órdenes. Hay que vigilar el coste y la latencia del bucle. |
| Riesgo | Un agente con credencial de core, o una memoria tratada como saldo oficial, duplica el libro o mueve dinero sin la clave de idempotencia. |
| Cuándo conviene | Cuando el banco quiere un recorrido conversacional encima de este canal, y el core sigue siendo el sistema de registro. |

Queda fuera de este ejemplo la voz de un contact center, el límite de una tarjeta y cualquier producto que el caso no recorre. La capa no sustituye a Payment Execution ni a Position Keeping. Si el modelo se equivoca, la API y el core pueden rechazar. Ese rechazo no se corrige con un segundo cargo.

## Diagramas

La vista de contexto es un diagrama de bloques. El resto de las vistas UML usa actores, casos de uso, clases, componentes, interfaces, nodos, artefactos, líneas de vida y estados. La topología de red no es UML: es el plano de tráfico con iconos de draw.io. La fuente editable de esa lámina es [diagramas/drawio/topologia-red-hibrida.drawio](../diagramas/drawio/topologia-red-hibrida.drawio).

### Vista de contexto

**Pregunta que responde.** Quién participa y qué tipo de relación los une, sin puertos ni tablas.

**Notación.** Bloques y actores. Las cajas AWS y Centro de datos marcan el límite administrativo. La cámara queda fuera de ambos.

<figure class="apaisada">
<img src="../diagramas/export/contexto.svg" alt="Vista de contexto de Banco Horizonte">
<figcaption>Figura 1. Vista de contexto.</figcaption>
</figure>

**Cómo leerlo.** El cliente usa la app. La app entra por el borde. El canal, en la capa de experiencia, valida el token con el IdP y guarda el Payment Order. Saldo y transferencia interna son llamadas síncronas al core, que cumple Current Account y Position Keeping. El envío a la cámara es asíncrono: una cola lo reintenta, como parte de Payment Execution. El core liquida con la cámara. La entrega construye la imagen si las pruebas pasan, la despliega en el canal y manda el paquete de la app al teléfono. La nota recuerda que el asiento lo escribe el core, no el pipeline.

**Qué omite.** Subredes, tiempos, estados de la orden y el detalle interno del servicio de transferencias.

### Casos de uso

**Pregunta que responde.** Qué puede pedir el cliente y qué sistemas participan en esa petición.

**Notación.** UML 2.5. El óvalo es un caso de uso. `«include»` significa que el caso base siempre incorpora al otro. `«extend»` significa que el caso que extiende ocurre en una condición. La flecha de extensión va del caso que extiende hacia el caso base.

<figure class="apaisada">
<img src="../diagramas/export/casos-de-uso.svg" alt="Casos de uso de la banca digital">
<figcaption>Figura 2. Casos de uso.</figcaption>
</figure>

**Cómo leerlo.** El cliente se autentica, consulta el saldo, transfiere dentro del banco y paga a otro banco. Los cuatro incluyen la validación del token, que realiza el IdP. Transferir y pagar incluyen reservar fondos en el core. Rechazar orden extiende esas dos cuando fallan los datos, el límite, los fondos o la cámara. La cámara participa en el pago a otro banco. Consultar saldo y reservar fondos hablan con el core.

**Qué omite.** El orden temporal de los mensajes, el estado intermedio de la orden y la publicación de una versión. Publicar no es un caso del cliente: está en el despliegue. El tiempo de la orden está en las secuencias y en los estados.

### Componentes del canal

**Pregunta que responde.** Cómo se reparte el canal y qué sistemas quedan fuera de él.

**Notación.** Diagrama de componentes UML. El paquete del canal es su límite. Entrega es el pipeline que lo publica. Los cilindros son almacenes. El otro paquete agrupa sistemas que el canal usa y no posee.

<figure>
<img src="../diagramas/export/componentes.svg" alt="Componentes del canal">
<figcaption>Figura 3. Componentes del canal y sistemas externos.</figcaption>
</figure>

**Cómo leerlo.** El pipeline prueba y publica una imagen. Esa imagen despliega el BFF, la consulta de saldo y transferencias. El BFF habla con la consulta de saldo, con transferencias y con el IdP. La consulta es la lectura de Current Account: mira la caché y, cuando hace falta el dato contable, el core. Transferencias guarda el Payment Order en Órdenes, pide reserva y asiento al core en síncrono, y publica el pendiente en la cola de envío. Esa cola entrega a la cámara y, si agota los intentos, aparta el mensaje. Ese tramo es Payment Execution: la cola lo coordina y el core lo contabiliza en Position Keeping. Órdenes está marcada Multi-AZ: la aceptación no depende de una sola zona.

**Qué omite.** Las clases internas del servicio de transferencias y la red física. El bajo nivel abre ese servicio. La topología abre la red.

### Servicio de transferencias

**Pregunta que responde.** Qué piezas recorre una orden dentro del servicio, ya en bajo nivel.

**Notación.** Componentes UML 2.5 e interfaces en forma de pirulí. La interfaz es el contrato hacia afuera: Orden HTTP hacia el BFF, Core bancario hacia el libro, Cámara hacia el riel.

<figure>
<img src="../diagramas/export/bajo-nivel.svg" alt="Componentes del servicio de transferencias">
<figcaption>Figura 4. Bajo nivel del servicio de transferencias.</figcaption>
</figure>

**Cómo leerlo.** La orden baja de la API a validación, a límites y a reserva. Reserva guarda la orden y la clave, y pide al adaptador de core la reserva o el asiento en síncrono. Si el pago es interbancario, deja un pendiente en el outbox y lo publica en la cola. La cola entrega al adaptador de cámara. Los intentos agotados salen a la cola de mensajes agotados. Si límites o validación rechazan, el flujo no llega a reservar ni a publicar.

**Qué omite.** El esquema de tablas, el formato del mensaje a la cámara, el código de cada componente y el pipeline. La entrega de esa imagen está en los componentes y en el despliegue.

### Clases de la orden

**Pregunta que responde.** Qué datos conserva el canal sobre una orden, y qué se niega a conservar como si fuera el libro.

**Notación.** Diagrama de clases UML. Las enumeraciones fijan valores cerrados. Los números en los extremos son multiplicidades. `0..1` es un destino opcional: la transferencia interna puede ir a otra cuenta propia y el pago interbancario lleva beneficiario.

<figure class="apaisada">
<img src="../diagramas/export/clases.svg" alt="Clases de la orden de pago">
<figcaption>Figura 5. Modelo del canal para una orden de pago.</figcaption>
</figure>

**Cómo leerlo.** `OrdenDePago` es el Payment Order del canal: tipo, estado, monto y cuenta de origen. Puede tener un beneficiario. Conserva cero o más `ReferenciaDeAsiento`, cada una con el identificador que devolvió el core, el sentido y el importe. Esa referencia apunta a Position Keeping; no es el asiento. `CuentaVista` es la proyección de Current Account: número enmascarado y moneda. El saldo contable no es un atributo de esta clase.

**Qué omite.** El modelo completo del core, el plan de cuentas y los asientos de otros productos.

### Despliegue

**Pregunta que responde.** En qué nodos corren las piezas, todavía en notación UML y sin iconos de red.

**Notación.** Diagrama de despliegue UML. El nodo es un entorno de ejecución. El artefacto es lo que se despliega ahí. El cilindro es un almacén.

<figure class="apaisada">
<img src="../diagramas/export/despliegue.svg" alt="Despliegue híbrido">
<figcaption>Figura 6. Despliegue híbrido.</figcaption>
</figure>

**Cómo leerlo.** El repositorio pasa por pruebas. Si pasan, la imagen queda en el registro y se despliega en Fargate. El mismo resultado entrega el paquete de la app al teléfono, y la app entra por HTTPS a CloudFront. CloudFront, WAF y API Gateway forman el borde. Fargate corre en dos zonas y aloja el BFF, la consulta de saldo y transferencias. ElastiCache tiene réplica, las órdenes son Multi-AZ y Secrets Manager guarda las credenciales. Transferencias publica en la cola; la cola llega a la cámara y, si agota los intentos, a los mensajes agotados. El centro de datos contiene el IdP y el core, y el core contiene el libro mayor. Las flechas de enlace privado son el camino síncrono de saldo y de asiento. La flecha de despliegue termina en Fargate: no entra al centro de datos.

**Qué omite.** Subredes, firewalls, el respaldo del enlace, Route 53 y Shield. La arquitectura edge completa está en la topología.

### Secuencia de la transferencia interna

**Pregunta que responde.** En qué orden se hablan las partes cuando el dinero se mueve dentro del banco, y qué pasa si la clave ya se usó.

**Notación.** Diagrama de secuencia UML. La línea continua es una llamada. La punteada es el regreso. El marco `alt` separa la clave repetida de la clave nueva.

El inicio de sesión y la consulta de saldo no tienen secuencia propia porque repiten el mismo borde: token en la entrada, y una lectura que puede resolverse en caché o en el core. Esos dos recorridos están escritos en el caso, más arriba.

<figure>
<img src="../diagramas/export/secuencia-interna.svg" alt="Secuencia de la transferencia interna">
<figcaption>Figura 7. Transferencia interna.</figcaption>
</figure>

**Cómo leerlo.** El cliente envía `POST /transferencias` con la clave de idempotencia. API Gateway ya autenticó la llamada. Transferencias busca la clave. Si existe, devuelve la respuesta guardada y no vuelve a llamar al core. Si es nueva, valida cuenta, monto y límite, pide al core el débito y el crédito con la misma clave de negocio, guarda el estado y responde liquidada o rechazada. La leyenda marca que este recorrido es síncrono y no usa la cola.

**Qué omite.** El pago a otro banco, el outbox y el segundo factor del login.

### Secuencia del pago interbancario

**Pregunta que responde.** Cómo una orden se acepta ya, y se liquida o se revierte después.

**Notación.** La misma de la secuencia anterior, con tres tramos: aceptación, envío y resultado. API Gateway no se repite: las dos órdenes entran por el mismo borde.

<figure>
<img src="../diagramas/export/secuencia-interbancaria.svg" alt="Secuencia del pago interbancario">
<figcaption>Figura 8. Pago interbancario.</figcaption>
</figure>

**Cómo leerlo.** Transferencias valida, reserva en el core y registra el pendiente en el outbox antes de responder `202 aceptada`. El outbox publica en la cola. El adaptador envía a la cámara con la misma clave y borra el mensaje solo si hay acuse. Si no hay acuse y quedan intentos, la cola vuelve a entregar. Si se agotan, el mensaje pasa a mensajes agotados y la orden queda en revisión, con la reserva todavía en el core. Cuando la cámara informa el resultado, el adaptador pide al core confirmar el débito o liberar la reserva.

**Qué omite.** El contenido del mensaje de la cámara y el temporizador exacto entre intentos. El criterio sí está: la misma clave de negocio en cada reenvío, y no se borra el mensaje antes del acuse.

### Estados de la orden

**Pregunta que responde.** Qué vidas distintas tiene la orden y qué evento la hace cambiar.

**Notación.** Máquina de estados UML. El punto negro es el inicio. El punto con aro es el fin. La etiqueta de la flecha es el evento.

<figure>
<img src="../diagramas/export/estados.svg" alt="Estados de la orden de pago">
<figcaption>Figura 9. Estados de la orden.</figcaption>
</figure>

**Cómo leerlo.** La orden nace en borrador. Pasa a validada si los datos y el límite cuadran, o a rechazada si no. Validada pasa a fondos reservados cuando el core acepta, o a rechazada si no hay fondos. Desde fondos reservados hay tres salidas. La transferencia interna va directo a liquidada, porque el core ya contabilizó. El pago interbancario pasa a enviada cuando la cámara acusa recibo, y de ahí a liquidada o rechazada. Si la cola agota los reintentos, la orden pasa a en revisión y la reserva sigue. Desde revisión se puede reencolar hasta el acuse, o liberar la reserva y rechazar. Rechazada termina si nunca hubo reserva. Si la había, el core la libera y la orden queda reversada.

**Qué omite.** Los temporizadores de operación y los estados internos del core. Cada reintento de la cola, mientras queden intentos, no cambia el estado: la orden sigue en fondos reservados. Una orden enviada que no recibe resultado sigue enviada hasta que la operación del banco la resuelva.

### Topología de red

**Pregunta que responde.** Por qué redes viaja el tráfico y qué queda cerrado a internet.

**Notación.** No es UML. Es una lámina draw.io. Los iconos de AWS usan la familia AWS4. El firewall, el servidor, la base y el edificio de la cámara usan iconos de red de draw.io. La línea continua es tráfico de negocio. La línea morada discontinua es la VPN de respaldo. La línea roja discontinua es la lectura del secreto.

<figure class="apaisada">
<img src="../diagramas/export/topologia-red-hibrida.png" alt="Topología híbrida">
<figcaption>Figura 10. Topología híbrida. Fuente editable: <code>diagramas/drawio/topologia-red-hibrida.drawio</code>.</figcaption>
</figure>

**Cómo leerlo.** Abajo a la izquierda, la entrega no es tráfico del cliente: el pipeline pasa el cambio a las pruebas y, si pasan, al registro de imágenes. La línea naranja discontinua despliega esa imagen en Fargate. A la izquierda, la arquitectura edge queda fuera de la región. El cliente resuelve el nombre en Route 53 y la app abre HTTPS contra CloudFront. Shield protege ese borde. WAF inspecciona y entrega el tráfico filtrado a API Gateway, en la subred pública. La región marca dos zonas. API Gateway entra por VPC Link a Fargate, en la subred privada, con tareas en las dos zonas. Fargate lee el saldo informativo en ElastiCache, que tiene réplica, publica en la cola de envío y, si los intentos se agotan, el mensaje sigue a mensajes agotados. Lee el secreto con una llamada discontinua y habla con el core por Direct Connect, con mTLS. Direct Connect llega al firewall perimetral por el enlace privado. La VPN de respaldo llega al mismo firewall si el enlace principal no está. Detrás están el firewall interno, el core y el libro mayor. El egreso hacia la cámara sale del firewall perimetral. El IdP no tiene icono propio: vive en la zona interna y el token viaja por el mismo enlace privado.

**Qué omite.** Rangos de direcciones, reglas concretas de firewall y una segunda región. La continuidad dibujada es la de una zona y la del enlace. El segundo sitio del core, si el banco lo tiene, es de su plan y no de esta lámina. Los agentes no aparecen aquí: entran por el mismo borde y no abren un enlace nuevo al core. Su reparto está en la figura siguiente.

### Capa multiagente

**Pregunta que responde.** Quién compone el recorrido cuando el cliente habla con agentes, y qué sistemas siguen dueños del dinero.

**Notación.** Diagrama de componentes. El paquete Experiencia es la capa de BIAN donde viven los agentes. Las herramientas son las APIs que el canal ya expone. El paquete de negocio y datos es el core.

<figure>
<img src="../diagramas/export/multiagente.svg" alt="Capa multiagente sobre el canal">
<figcaption>Figura 11. Capa multiagente. Compone el recorrido y llama a las APIs del canal.</figcaption>
</figure>

**Cómo leerlo.** El cliente llega autenticado. El orquestador clasifica con el agente de intención y reparte. El de saldo solo llama a la API de saldo. El de pagos llama a la API de órdenes con una clave, después de confirmar monto, origen y destino. Esas dos APIs son las únicas que siguen hacia el core, donde están Current Account y Position Keeping. La nota de la API de órdenes recuerda que Payment Execution sigue en el core y en la cámara. La memoria guarda el hilo de la conversación y no autoriza el débito. El agente de intención y el de políticas no tienen flecha hacia el dinero.

**Qué omite.** El texto de la instrucción de cada agente, el nombre del modelo, la red y los estados de la orden. Esos estados siguen siendo los de la figura 9. La topología no cambia: no hay un camino nuevo al centro de datos.

## Trazabilidad del pago interbancario

La misma orden se puede seguir de vista en vista. Si una vista no puede nombrar el paso, el dibujo o el texto se quedó corto.

| Vista | Qué se ve de esa orden |
| --- | --- |
| Contexto | Saldo y transferencia van al core en síncrono. La cámara recibe por una cola que reintenta. La entrega despliega el canal y no escribe el asiento. |
| Casos de uso | "Pagar a otro banco" incluye token y reserva, lo realiza el cliente, interviene la cámara y puede extenderse en un rechazo. |
| Componentes | La imagen desplegada contiene el BFF, saldo y transferencias. Transferencias reserva en el core, publica en la cola y aparta el mensaje si agota los intentos. |
| Bajo nivel | Validación, límites, reserva síncrona, outbox, cola, mensajes agotados y adaptador de cámara. |
| Clases | `TipoOrden.INTERBANCARIA`, beneficiario obligatorio en la práctica del caso, referencias de asiento de la reserva y del resultado. |
| Despliegue | La orden la atiende la imagen que salió del registro después de las pruebas. Fargate está en dos zonas, las órdenes son Multi-AZ y el core no viaja en esa imagen. |
| Secuencia | Aceptación con 202, publicación, reintento o agotado, resultado que confirma o libera. |
| Estados | Incluye en revisión cuando la cola se agota y la reserva sigue. La transferencia interna no pasa por ahí. |
| Topología | La imagen entra a Fargate por el despliegue, no por el borde del cliente. Dos zonas, réplica de caché, cola en la subred privada, enlace privado y VPN de respaldo. |
| Multiagente | El agente de pagos no habla con la cámara ni con el core. Deja el Payment Order en la API de órdenes, con una sola clave. El asiento sigue en Position Keeping. |

## Convenciones de notación

Los diagramas UML de esta guía ilustran UML 2.5 con un subconjunto estable:

- Actor, caso de uso, `«include»` y `«extend»`.
- Clase, enumeración, asociación y multiplicidad.
- Componente, interfaz proporcionada y dependencia.
- Nodo, artefacto y asociación de comunicación en el despliegue.
- Línea de vida, mensaje síncrono, retorno, fragmento `alt` y cola como participante del envío.
- Estado, transición, estado inicial y estado final.

Queda fuera de los dibujos el resto del lenguaje: OCL, puertos con conectores detallados, diagramas de tiempo, de comunicación y de paquetes de todo el banco, perfiles y el metamodelo. Los nombres de las clases van en español de dominio, en PascalCase, para que el dibujo y el glosario usen las mismas palabras.

La vista de contexto es a propósito un diagrama de bloques. Mezclarla con clases o con iconos de producto escondería la pregunta que debe responder: quién colabora con quién.

La topología usa iconos para que operaciones y arquitectura señalen el mismo objeto. El diagrama UML de despliegue y la lámina de red no se sustituyen: uno nombra artefactos y el otro nombra redes.

## Glosario

| Término | En este caso |
| --- | --- |
| Sistema de registro | El core. Único lugar que contabiliza. |
| Canal | App, borde y servicios que recogen la intención del cliente. |
| Arquitectura edge | Route 53, CloudFront, Shield y WAF, fuera de la región. Resuelve el nombre, termina TLS, cubre el volumen y filtra antes del origen. |
| Pipeline | Camino del cambio del canal: repositorio, pruebas, imagen y despliegue a Fargate. No publica el core. |
| Registro de imágenes | Guarda la imagen que pasó las pruebas. Volver atrás es desplegar una imagen que ya está ahí, sin tocar el libro. |
| Clave de idempotencia | Identificador que la app envía con la orden para que un reintento no la duplique. |
| Outbox | Registro local del envío pendiente, escrito junto con la orden, que un relevo publica en la cola. |
| Cola de envío | Mensajería del pago interbancario. Entrega el pendiente, lo reintenta y lo aparta si se agota. |
| Mensajes agotados | Cola donde queda un envío que superó los intentos del ejemplo, sin liberar la reserva por sí sola. |
| Zona de disponibilidad | Centro aislado dentro de la región. El canal usa dos para seguir atendiendo si una cae. |
| Reserva | Retención de fondos en el core antes de conocer el resultado de la cámara. |
| Asiento | Apunte de partida doble en el libro mayor. |
| Cuenta vista | Proyección enmascarada de la cuenta. En BIAN, Current Account. No es el saldo contable. |
| Service domain | Capacidad de negocio con un solo dueño. Este caso usa Current Account, Payment Order, Payment Execution y Position Keeping. |
| Payment Order | Instrucción de pago que guarda el canal. No es el asiento. |
| Payment Execution | Cumplimiento del pago: dentro del banco, o reserva, riel y confirmación. La cámara es el riel, no el dominio. |
| Position Keeping | Registro de posiciones y asientos en el core. El canal solo guarda la referencia. |
| Current Account | Cuenta a la vista. El canal la proyecta y la consulta. El saldo oficial está en el core. |
| Customer Access Entitlement | Qué cuentas puede usar el cliente autenticado. El IdP prueba quién es; no sustituye a este dominio. |
| Capa multiagente | Orquestador y especialistas en la experiencia. Componen el recorrido llamando a las APIs del canal. |
| Cámara | Riel interbancario genérico del ejemplo. |
| IdP | Proveedor de identidad del banco. Emite el token OIDC. |
| RTO | Tiempo objetivo para recuperar el servicio. Aquí, 30 minutos para el canal. |
| RPO | Datos que se acepta perder. Cero para la orden ya respondida; irrelevante para la caché. |
| mTLS | TLS en el que también se autentica quien llama, usado en el enlace al core. |
| VPC Link | Camino privado desde API Gateway hasta las tareas, sin publicarlas a internet. |

::: {.fuera-del-pdf}

## Regenerar los diagramas y el PDF {.unlisted}

La fuente de la guía es este Markdown. Los `.puml` generan los SVG. El `.drawio` genera el PNG de la red. El PDF se imprime desde el HTML que produce Pandoc, con el mismo texto y las mismas figuras.

Desde la raíz del repositorio:

```bash
bash scripts/build-pdf.sh
```

Hace falta Java, Graphviz (`dot`), Pandoc y Google Chrome. La primera ejecución descarga PlantUML a `tools/` e instala `puppeteer-core` para imprimir. Si draw.io está en `/Applications/draw.io.app`, el script también vuelve a exportar la topología. El PDF queda en `docs/guia-arquitectura-banca-digital.pdf`.

:::
