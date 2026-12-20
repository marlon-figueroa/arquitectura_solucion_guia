---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Arquitectura · vistas</p>
<p class="portada-titulo">Guía de arquitectura<br>4+1</p>
<p class="portada-caso">Caso didáctico · Banco Horizonte</p>
<div class="portada-capas">
<p><span>Lógica</span>Qué hace el sistema</p>
<p><span>Proceso</span>Cómo corre</p>
<p><span>Física</span>Dónde se despliega</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo documentar una arquitectura de solución con el modelo 4+1: vista lógica, de proceso, de desarrollo y física, unidas por escenarios. El hilo conductor es el canal de banca digital de Banco Horizonte.</p>
<ul class="portada-lista">
<li>Las cuatro vistas y el papel de los escenarios</li>
<li>Qué pregunta responde cada vista y qué omite</li>
<li>Un mismo pago interbancario, leído en las cinco vistas</li>
</ul>
<p class="portada-nota">Ejemplo didáctico. Banco Horizonte no es una institución real.</p>
</div>
</section>

# Guía de arquitectura 4+1

El modelo **4+1** describe un sistema con cuatro vistas concurrentes y un conjunto de escenarios que las atraviesa. Lo formuló Philippe Kruchten para que cada interesado lea el recorte que necesita, sin obligar a un solo diagrama a decirlo todo.

Esta guía enseña a usar ese modelo en una arquitectura de solución. El caso es **Banco Horizonte**, el mismo canal de banca digital de la guía de solución: el cliente se autentica, consulta saldo, transfiere dentro del banco y paga a otro banco. El canal vive en AWS. El core y el IdP siguen en el centro de datos.

La guía de banca digital recorre la solución completa, con topología y prácticas del sector. Esta guía se detiene en el método: qué vista dibujar, para quién, y cómo comprobar que las vistas cuentan la misma historia.

## Cómo usar esta guía

Orden recomendado:

1. Qué es el modelo 4+1 y por qué no basta un solo diagrama.
2. Los interesados y la vista que cada uno necesita.
3. Los escenarios, que son el «+1».
4. Las cuatro vistas: lógica, proceso, desarrollo y física.
5. El pago a otro banco, cruzado en las cinco vistas.
6. Cómo documentar, antipatrones, checklist y glosario.

Cada vista responde una pregunta. Si un diagrama intenta responder dos preguntas a la vez, suele volverse ilegible.

## Qué es el modelo 4+1

Una arquitectura de solución no cabe en una lámina. El usuario pregunta qué puede hacer. El desarrollador pregunta cómo se parte el código. Operaciones pregunta en qué nodo corre cada pieza y qué pasa si una zona cae. El analista de negocio pregunta qué ocurre cuando el cliente ordena un pago.

El modelo 4+1 separa esas preguntas:

| Vista | Pregunta | Interesado típico |
| --- | --- | --- |
| Lógica | Qué funciones y conceptos ofrece el sistema. | Usuario final, analista, diseñador. |
| Proceso | Cómo se ejecuta, se comunica y se recupera. | Integrador, rendimiento, operaciones. |
| Desarrollo | Cómo se organiza el software y el trabajo. | Programador, líder técnico. |
| Física | Dónde corre cada artefacto y por qué red viaja. | Infraestructura, seguridad, operaciones. |
| Escenarios (+1) | Qué historia de uso une y valida las cuatro. | Todos: es el hilo común. |

Las cuatro vistas no son fases. Se dibujan en paralelo y se corrigen entre sí. Un escenario que no encuentra su clase en la vista lógica, su proceso en ejecución o su nodo en el despliegue revela un hueco.

<figure>
<img src="../diagramas/export/cuatro-mas-uno.svg" alt="Modelo 4+1 con escenarios en el centro">
<figcaption>Figura 1. Modelo 4+1. Las cuatro vistas rodean a los escenarios. Fuente editable: <code>diagramas/uml/cuatro-mas-uno.puml</code>.</figcaption>
</figure>

Kruchten publicó el modelo en 1995, cuando UML aún no era el lenguaje común. Hoy cada vista se suele dibujar con un diagrama UML distinto. El modelo no obliga a UML: obliga a no mezclar intereses.

## El caso en una página

Banco Horizonte ofrece un canal digital. El cliente usa la app. El IdP autentica. El core guarda el saldo y escribe el asiento. La cámara liquida el pago a otro banco.

Reglas que las cinco vistas deben respetar:

1. El canal acepta la orden y guarda su estado. El asiento lo escribe el core.
2. Un débito no usa la caché de saldo.
3. El pago interbancario se acepta primero y se envía después, con reintentos.
4. La misma clave de idempotencia evita cobrar dos veces el mismo intento.
5. Publicar una versión no es un caso de uso del cliente: pertenece a desarrollo y a física.

Si una vista contradice una de estas reglas, la vista está mal, no la regla.

## Vista +1 · escenarios

Los escenarios son casos de uso relevantes, no un inventario de todas las pantallas. Cada uno nombra actores, precondiciones, el flujo principal, los fallos que importan y el resultado observable.

En este caso bastan cuatro escenarios de cliente:

| Escenario | Resultado observable |
| --- | --- |
| Autenticarse | El canal recibe un token válido. No guarda la contraseña. |
| Consultar saldo | El cliente ve un saldo, marcado según venga de caché o del core. |
| Transferir internamente | El core reserva y asienta. El canal muestra el estado final. |
| Pagar a otro banco | El canal acepta, el core reserva, la cámara liquida o rechaza. |

<figure>
<img src="../diagramas/export/cuatro-mas-uno-escenarios.svg" alt="Escenarios de Banco Horizonte">
<figcaption>Figura 2. Vista +1. El cliente dispara los escenarios; los pasos incluidos y los actores secundarios quedan a la derecha. Fuente editable: <code>diagramas/uml/cuatro-mas-uno-escenarios.puml</code>.</figcaption>
</figure>

**Cómo leerlo.** El cliente se autentica, consulta, transfiere o paga. Las flechas `<<include>>` marcan pasos obligatorios: todos validan el token con el IdP; transferir y pagar reservan fondos en el core. Consultar saldo también lee el core. Solo el pago a otro banco habla con la cámara. El diagrama omite el tiempo: eso es de la vista de proceso y de la secuencia.

Un escenario útil cabe en media página. Si hace falta un libro, el escenario está mezclando diseño interno.

## Vista lógica

La vista lógica describe el sistema como lo entiende el usuario y el analista: funciones, conceptos y reglas. En UML suele ser un diagrama de clases, de paquetes o de componentes de alto nivel. Aquí el centro es la **orden de pago**.

<figure>
<img src="../diagramas/export/cuatro-mas-uno-logica.svg" alt="Vista lógica de la orden de pago">
<figcaption>Figura 3. Vista lógica. La orden compone un monto y se asocia a origen, destino, estado y asiento. Fuente editable: <code>diagramas/uml/cuatro-mas-uno-logica.puml</code>.</figcaption>
</figure>

**Cómo leerlo.** `OrdenDePago` tiene identidad y clave de idempotencia. `TipoOrden` y `EstadoOrden` son enumeraciones. El monto es un `Dinero` compuesto: el diamante indica que pertenece a la orden. El origen es una `CuentaVista`, proyección del canal: el saldo verdadero sigue en el core. El destino, cuando el pago es a otro banco, es un `Beneficiario`. Las `ReferenciaDeAsiento` apuntan al asiento del core; no sustituyen el libro mayor. Las dependencias punteadas dicen que la orden pide reserva al core y, si es interbancaria, envío a la cámara.

**Qué omite.** Servidores, colas, repositorios y nombres de tabla. Eso pertenece a proceso, desarrollo o física.

Una vista lógica sana se puede leer en voz alta con el analista. Si aparecen nombres de frameworks, se coló la vista de desarrollo.

## Vista de proceso

La vista de proceso describe el sistema en ejecución: procesos, hilos, mensajes, concurrencia y fallos. Responde qué es síncrono, qué es asíncrono y qué ocurre cuando un colaborador no contesta.

<figure>
<img src="../diagramas/export/cuatro-mas-uno-proceso.svg" alt="Vista de proceso del pago interbancario">
<figcaption>Figura 4. Vista de proceso. La aceptación es síncrona; el envío a la cámara vive en otro proceso. Fuente editable: <code>diagramas/uml/cuatro-mas-uno-proceso.puml</code>.</figcaption>
</figure>

**Cómo leerlo.** La app llama al BFF y el BFF a transferencias, en la misma petición. Transferencias pide la reserva al core antes de aceptar. Luego deja el estado y el pendiente en Órdenes. La cola entrega ese pendiente al adaptador, que habla con la cámara y, según el resultado, confirma o libera en el core. Si se agotan los intentos, el mensaje pasa a la cola de agotados y la reserva sigue en revisión.

**Qué omite.** El vocabulario de clases y el nombre del cluster. Una cola aquí es un mecanismo de ejecución, no un producto de nube. El producto aparece en la vista física.

La regla práctica: si el cliente espera la respuesta en la misma llamada, el tramo es síncrono. Si el trabajo puede seguir cuando la app ya cerró la pantalla, el tramo es asíncrono.

## Vista de desarrollo

La vista de desarrollo describe el software como lo ve quien lo construye: módulos, capas, repositorio y entrega. No describe el dinero. Describe quién puede cambiar cada pieza sin romper al vecino.

<figure>
<img src="../diagramas/export/cuatro-mas-uno-desarrollo.svg" alt="Vista de desarrollo del canal">
<figcaption>Figura 5. Vista de desarrollo. Capas del canal y pipeline de entrega. Fuente editable: <code>diagramas/uml/cuatro-mas-uno-desarrollo.puml</code>.</figcaption>
</figure>

**Cómo leerlo.** La app llama al BFF. El BFF llama a consulta de saldo y a transferencias. Esos módulos de aplicación usan el dominio `orden-de-pago` y la infraestructura: clientes del core y del IdP, persistencia de órdenes y mensajería. El pipeline prueba y publica una imagen. El registro entrega esa imagen a los módulos que se despliegan.

**Qué omite.** El saldo del cliente y la zona de AWS. Un módulo no es un servidor. `transferencias` puede correr en varias tareas de Fargate y seguir siendo un solo módulo.

La dependencia correcta va hacia adentro: presentación conoce aplicación; aplicación conoce dominio e infraestructura. El dominio no importa el cliente HTTP del core.

## Vista física

La vista física, también llamada de despliegue, asigna artefactos a nodos y muestra la red. Responde dónde corre cada pieza, qué enlace usa y qué queda fuera del perímetro del canal.

<figure class="apaisada">
<img src="../diagramas/export/cuatro-mas-uno-fisica.svg" alt="Vista física del canal híbrido">
<figcaption>Figura 6. Vista física. El teléfono entra por el borde de AWS; el core y el IdP siguen en el centro de datos. Fuente editable: <code>diagramas/uml/cuatro-mas-uno-fisica.puml</code>.</figcaption>
</figure>

**Cómo leerlo.** La app, en el teléfono, entra por HTTPS al borde: CloudFront, WAF y API Gateway. El borde entrega al BFF en ECS Fargate, repartido en dos zonas. El BFF llama a saldo y a transferencias. Transferencias escribe Órdenes Multi-AZ y publica en la cola. El adaptador consume la cola y habla con la cámara. Saldo, transferencias y adaptador llegan al core por enlace privado. El BFF valida el token contra el IdP.

**Qué omite.** Las clases de la orden y el orden exacto de los mensajes. Un nodo no es un módulo: Fargate puede hospedar varios artefactos.

La vista física es la que operaciones puede contrastar con la cuenta de nube y con el centro de datos. Si un artefacto no tiene nodo, no está desplegado.

## Un escenario que cruza las vistas

El pago a otro banco es el escenario que más exige al modelo, porque recorre aceptación síncrona, envío asíncrono y dos sistemas externos.

<figure>
<img src="../diagramas/export/cuatro-mas-uno-secuencia.svg" alt="Secuencia del pago a otro banco">
<figcaption>Figura 7. Escenario de pago interbancario. La misma historia, en el tiempo, con liquidación y rechazo en ramas distintas. Fuente editable: <code>diagramas/uml/cuatro-mas-uno-secuencia.puml</code>.</figcaption>
</figure>

La misma historia, vista por vista:

| Vista | Qué debe aparecer en este escenario |
| --- | --- |
| Escenarios | El cliente paga a otro banco. Core y cámara participan. |
| Lógica | `OrdenDePago`, `Beneficiario`, reserva y referencia de asiento. |
| Proceso | Petición síncrona hasta el 202; cola, adaptador y reintentos después. |
| Desarrollo | Módulos `bff-movil`, `transferencias`, `adaptador-camara` y `orden-de-pago`. |
| Física | Teléfono, borde, Fargate, Órdenes, cola, core, IdP y cámara. |

Si el 202 aparece en la secuencia y la vista de proceso dibuja una llamada síncrona hasta la cámara, las vistas no cuentan la misma historia. El escenario sirve precisamente para cazar esa contradicción.

## Cómo documentar con 4+1

Un documento útil no empieza por la herramienta de dibujo. Empieza por el recorte:

1. **Nombrar el sistema y lo que queda fuera.** Aquí, el canal. El core es sistema de registro, no un módulo del canal.
2. **Elegir pocos escenarios.** Los que mueven dinero, identidad o un fallo caro.
3. **Dibujar la vista lógica** con el vocabulario de esos escenarios.
4. **Dibujar la vista de proceso** con lo síncrono, lo asíncrono y los reintentos.
5. **Dibujar la vista de desarrollo** con módulos y dependencias permitidas.
6. **Dibujar la vista física** con nodos, artefactos y enlaces.
7. **Cruzar un escenario** en las cinco vistas y corregir contradicciones.
8. **Anotar lo que cada vista omite.** El hueco explícito evita que el lector invente.

Cada vista cabe en una ficha corta: pregunta, interesados, diagrama, cómo leerlo, qué omite. Esa ficha es más útil que un diagrama sin leyenda.

No hace falta un diagrama por cada clase de UML. Hace falta que cada pregunta tenga un sitio. Un contexto de bloques puede abrir el documento; no sustituye a las cuatro vistas.

## Relación con UML y con la guía de banca

| Vista 4+1 | Diagrama habitual en este caso |
| --- | --- |
| Escenarios | Casos de uso y secuencia del pago. |
| Lógica | Clases de la orden. |
| Proceso | Flujo de ejecución, secuencia y estados. |
| Desarrollo | Módulos, capas y pipeline. |
| Física | Despliegue y, si hace falta, topología de red. |

La guía de arquitectura de banca digital usa esas figuras para explicar la solución. Esta guía usa un subconjunto para enseñar el método. Los nombres del caso coinciden a propósito: así se puede pasar de una guía a la otra sin cambiar de banco.

C4, cuando el equipo ya lo usa, puede alojar las mismas preguntas: contexto y contenedores se acercan a física y desarrollo; componentes se acercan a lógica. El modelo 4+1 no compite con C4. Recuerda que un solo nivel de C4 tampoco habla a todos los interesados.

## Antipatrones

| Antipatrón | Qué provoca | Corrección |
| --- | --- | --- |
| Un diagrama que lo muestra todo | Nadie encuentra su pregunta. | Separar vistas y declarar qué omite cada una. |
| Vista lógica con nombres de nube | El analista lee infraestructura. | Dejar nodos y productos para la vista física. |
| Vista física sin artefactos | No se sabe qué se despliega. | Poner el artefacto dentro del nodo. |
| Escenarios de relleno | El «+1» no valida nada. | Elegir historias con dinero, identidad o fallo. |
| Vistas que no se cruzan | Cada lámina cuenta un sistema distinto. | Recorrer un escenario en las cinco vistas. |
| Proceso dibujado como desarrollo | Se confunde módulo con hilo. | El módulo vive en el repositorio; el proceso, en ejecución. |
| Física sin el sistema de registro | Parece que el canal escribe el libro. | Dejar el core fuera del perímetro del canal. |

## Checklist

- [ ] Sistema y frontera escritos en una página.
- [ ] Interesados nombrados, con la vista que lee cada uno.
- [ ] Escenarios pocos, con resultado observable.
- [ ] Vista lógica en vocabulario de negocio.
- [ ] Vista de proceso con síncrono, asíncrono y fallo.
- [ ] Vista de desarrollo con módulos y dependencias permitidas.
- [ ] Vista física con nodos, artefactos y enlaces.
- [ ] Un escenario cruzado en las cinco vistas, sin contradicción.
- [ ] Cada figura dice qué omite.
- [ ] El sistema de registro queda identificado.

## Glosario

| Término | En este documento |
| --- | --- |
| 4+1 | Modelo de Kruchten: cuatro vistas y escenarios que las unen. |
| Vista | Recorte de la arquitectura para un interés y un interesado. |
| Escenario | Historia de uso que recorre las vistas y las valida. |
| Vista lógica | Funciones y conceptos que ofrece el sistema. |
| Vista de proceso | Ejecución, concurrencia, mensajes y fallos. |
| Vista de desarrollo | Módulos, capas, repositorio y entrega. |
| Vista física | Nodos, artefactos, redes y despliegue. |
| Interesado | Persona que necesita una pregunta respondida: usuario, desarrollo, operaciones. |
| Artefacto | Pieza desplegable: imagen, paquete de la app, configuración. |
| Nodo | Dónde corre un artefacto: teléfono, Fargate, core. |
| Síncrono | El llamador espera la respuesta en la misma conversación. |
| Asíncrono | El trabajo sigue después de aceptar la petición. |
| Idempotencia | Repetir la misma clave no duplica el efecto. |
| Sistema de registro | Sistema dueño del dato. Aquí, el core para el saldo y el asiento. |
| Outbox | Pendiente guardado junto al estado, para publicar después sin perder el envío. |
| Canal | Sistema que atiende al cliente. No escribe el libro mayor. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

```bash
bash scripts/build-arquitectura-4-mas-1-pdf.sh
```

El script regenera los SVG de PlantUML y luego `docs/arquitectura-4-mas-1.pdf`.

:::
