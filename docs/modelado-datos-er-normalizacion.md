---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Datos · modelo relacional</p>
<p class="portada-titulo">Modelado ER,<br>normalización<br>e índices</p>
<p class="portada-caso">Conceptual · Lógico · Físico</p>
<div class="portada-capas">
<p><span>Entender</span>Diagramas y cardinalidad</p>
<p><span>Diseñar</span>Tablas y restricciones</p>
<p><span>Desplegar</span>DDL e índices</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Guía para pasar del lenguaje de negocio a un esquema relacional normalizado: diagrama entidad–relación, niveles conceptual, lógico y físico, formas normales 1ª a 5ª con ejemplos, e índices con SQL genérico y notas para PostgreSQL y SQL Server.</p>
<ul class="portada-lista">
<li>Un mismo caso: sistema de pedidos</li>
<li>Metodología paso a paso para cada diagrama</li>
<li>Normalización con tablas antes y después</li>
<li>Índices alineados a consultas reales</li>
</ul>
<p class="portada-nota">Ejemplo didáctico. Nombres de tablas y datos son ficticios.</p>
</div>
</section>

# Modelado entidad–relación, normalización e índices

Esta guía explica cómo **modelar datos en tres niveles** (conceptual, lógico y físico), cómo **normalizar** un diseño hasta la quinta forma normal cuando hace falta, y cómo **elegir índices** sin duplicar el modelo de negocio en el disco.

El hilo conductor es un **sistema de pedidos** de una tienda en línea: clientes, productos, pedidos y líneas. Las mismas reglas de negocio reaparecen en cada sección para que veas el viaje completo, no piezas sueltas.

## Cómo usar esta guía

Orden recomendado:

1. Los tres niveles de modelado y para quién sirve cada uno.
2. Notación del diagrama entidad–relación (ER).
3. Metodología para elaborar cada diagrama.
4. Normalización de 1NF a 5NF sobre el ejemplo.
5. Índices físicos y comparativa breve PostgreSQL / SQL Server.
6. Checklist y antipatrones.
7. Glosario de términos.

No sustituye el tuning de un motor concreto ni el gobierno de datos del banco; sirve como **marco de trabajo** antes de abrir un diseñador gráfico o escribir DDL.

## Modelo de datos, esquema y motor

| Concepto | Qué es | Ejemplo en esta guía |
| --- | --- | --- |
| **Modelo de datos** | Reglas y vocabulario: qué existe y cómo se relaciona | “Un pedido pertenece a un cliente y tiene muchas líneas” |
| **Esquema lógico/físico** | Tablas, columnas, tipos, claves, índices en un SGBD | Tabla `pedido` con `id_cliente` FK |
| **Motor (SGBD)** | Software que almacena, valida y ejecuta SQL | PostgreSQL, SQL Server, etc. |

El **diagrama ER** suele vivir en conceptual y lógico. El **DDL** (`CREATE TABLE`, índices) es el artefacto físico. Cambiar de motor no debería reescribir el modelo de negocio; sí puede cambiar tipos, índices clustered y opciones de almacenamiento.

## Tres niveles: conceptual, lógico y físico

| Nivel | Audiencia | Contenido típico | Omitir a propósito |
| --- | --- | --- | --- |
| **Conceptual** | Negocio, analistas, arquitectos | Entidades, relaciones, cardinalidades, reglas en lenguaje natural | Tipos `VARCHAR(32)`, motores, índices |
| **Lógico** | Diseñadores de datos, desarrolladores | Tablas, PK/FK, atributos, UNIQUE, CHECK | Filegroups, particiones, compresión |
| **Físico** | DBAs, equipos de plataforma | DDL, tipos concretos, índices, políticas de borrado, estadísticas | Detalle de pantallas o APIs |

Los tres son **refinamientos del mismo modelo**, no tres problemas distintos. Un error conceptual (tratar un atributo multivaluado como columna repetida) se paga caro en el físico aunque el DDL compile.

### Modelo conceptual

El conceptual responde: **¿qué cosas del mundo real importan y cómo se enlazan?**

Entidades de nuestro caso:

- **Cliente**: quien compra.
- **Pedido**: una orden en una fecha y estado.
- **Producto**: artículo del catálogo.
- **Línea de pedido**: asociación entre un pedido y un producto con cantidad y precio acordado en esa venta (relación **asociativa**; resuelve el N:M entre Pedido y Producto).

Cardinalidades clave:

| Relación | Cardinalidad | Pregunta que la fija |
| --- | --- | --- |
| Cliente – Pedido | 1 : N | Un cliente tiene muchos pedidos; un pedido es de un solo cliente |
| Pedido – Línea | 1 : N | Un pedido tiene al menos una línea en la práctica |
| Producto – Línea | 1 : N | Un producto puede aparecer en muchas líneas |

**Notación.** Las figuras usan una lectura tipo **Crow’s Foot** (pie de cuervo): `1`, `0..*`, `1..*`. En notación **Chen** las entidades son rectángulos y las relaciones rombos; la semántica es la misma, solo cambia el dibujo.

<figure class="apaisada">
<img src="../diagramas/export/er-pedidos-conceptual.svg" alt="Modelo conceptual de pedidos en notación de pata de cuervo">
<figcaption>Figura 1. Modelo conceptual en notación de pata de cuervo. La leyenda nombra cada relación. Fuente editable: <code>diagramas/uml/er-pedidos-conceptual.puml</code>.</figcaption>
</figure>

### Modelo lógico

El lógico traduce entidades a **relaciones (tablas)** y fija identificadores.

| Tabla | Clave primaria | Claves foráneas |
| --- | --- | --- |
| `cliente` | `id_cliente` | `id_ciudad` → `ciudad` |
| `ciudad` | `id_ciudad` | — |
| `producto` | `id_producto` | — |
| `pedido` | `id_pedido` | `id_cliente` → `cliente` |
| `linea_pedido` | `(id_pedido, num_linea)` | `id_pedido` → `pedido`, `id_producto` → `producto` |

Decisiones lógicas frecuentes:

- **Clave sustituta** (`id_*` numérico) frente a **natural** (`sku`, `email`): las surrogate simplifican FKs; las naturales exigen reglas de unicidad estrictas.
- **Precio en la línea**: el precio de lista vive en `producto`; el precio cobrado en la venta vive en `linea_pedido` (el histórico no debe cambiar si sube el catálogo).

<figure class="apaisada">
<img src="../diagramas/export/er-pedidos-logico.svg" alt="Modelo lógico relacional de pedidos en notación de pata de cuervo">
<figcaption>Figura 2. Modelo lógico. La clave va sobre la línea; PK, FK y UQ marcan el rol. La leyenda nombra cada relación. Fuente editable: <code>diagramas/uml/er-pedidos-logico.puml</code>.</figcaption>
</figure>

### Modelo físico

El físico es **implementable**: tipos, restricciones nombradas, acciones referenciales e índices iniciales.

Decisiones que el lógico no obliga:

| Tema | Opciones | Criterio |
| --- | --- | --- |
| Borrado de cliente | `ON DELETE RESTRICT` vs `SET NULL` en histórico | Ley y auditoría: a menudo no se borra, se anonimiza |
| Fechas | `TIMESTAMPTZ` (PostgreSQL) / `DATETIME2` (SQL Server) | Siempre en UTC en servidor |
| Dinero | `DECIMAL(12,2)` | Evitar `FLOAT` para importes |
| Esquemas | `ventas.cliente` | Separación por dominio o tenant |

Fragmento DDL representativo (SQL estándar con pequeñas variaciones por motor):

```sql
CREATE TABLE ciudad (
  id_ciudad     INT PRIMARY KEY,
  nombre          VARCHAR(80)  NOT NULL,
  zona_envio      VARCHAR(40)  NOT NULL
);

CREATE TABLE cliente (
  id_cliente    BIGINT PRIMARY KEY,
  nombre          VARCHAR(120) NOT NULL,
  email           VARCHAR(254) NOT NULL,
  id_ciudad       INT          NOT NULL,
  CONSTRAINT uq_cliente_email UNIQUE (email),
  CONSTRAINT fk_cliente_ciudad
    FOREIGN KEY (id_ciudad) REFERENCES ciudad (id_ciudad)
);

CREATE TABLE producto (
  id_producto   BIGINT PRIMARY KEY,
  sku             VARCHAR(32)  NOT NULL,
  descripcion     VARCHAR(200) NOT NULL,
  precio_lista    DECIMAL(12,2) NOT NULL,
  CONSTRAINT uq_producto_sku UNIQUE (sku)
);

CREATE TABLE pedido (
  id_pedido     BIGINT PRIMARY KEY,
  id_cliente      BIGINT       NOT NULL,
  fecha_pedido    TIMESTAMP    NOT NULL,
  estado          VARCHAR(20)  NOT NULL,
  CONSTRAINT fk_pedido_cliente
    FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente)
);

CREATE TABLE linea_pedido (
  id_pedido       BIGINT       NOT NULL,
  num_linea       SMALLINT     NOT NULL,
  id_producto     BIGINT       NOT NULL,
  cantidad        DECIMAL(10,3) NOT NULL,
  precio_unitario DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_pedido, num_linea),
  CONSTRAINT fk_linea_pedido
    FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
  CONSTRAINT fk_linea_producto
    FOREIGN KEY (id_producto) REFERENCES producto (id_producto),
  CONSTRAINT chk_cantidad_pos CHECK (cantidad > 0),
  CONSTRAINT chk_precio_pos CHECK (precio_unitario >= 0)
);
```

Los **índices** adicionales al PK se tratan en la sección final; la física empieza siempre por las consultas que más pesan.

## Diagrama entidad–relación: elementos y reglas

| Símbolo / idea | Significado |
| --- | --- |
| Entidad | Conjunto de instancias con identidad propia (Cliente, Pedido) |
| Atributo | Propiedad de una entidad (email del cliente) |
| Relación | Vínculo con cardinalidad mínima y máxima |
| Identificador | Atributo(s) que distinguen instancias (PK) |
| Entidad débil | Depende de otra para su identidad (poco usada; línea con PK compuesta es el patrón habitual) |
| Relación N:M | Casi siempre se descompone en dos 1:N más una tabla asociativa |

**Reglas prácticas al dibujar:**

1. Si un sustantivo tiene identidad propia y atributos, candidato a entidad.
2. Si un verbo conecta dos entidades, es relación; fija cardinalidad con escenarios (“¿puede existir pedido sin líneas?”).
3. Si un atributo se repite (`telefono1`, `telefono2`), no es atributo simple: es otra entidad o tabla hija (1NF).
4. Documenta reglas que el dibujo no muestra: “estado del pedido solo avanza en el orden pagado → enviado”.

## Cómo elaborar cada diagrama

Metodología reutilizable:

1. **Recolectar** sustantivos y verbos de historias de usuario o procesos.
2. **Conceptual**: entidades, relaciones, cardinalidades; validar con negocio en frases cortas.
3. **Lógico**: una tabla por entidad fuerte; N:M → tabla puente; PK y FK; unicidad de negocio (`email`, `sku`).
4. **Físico**: tipos, `NOT NULL`, CHECK, FK con acción de borrado; listar **consultas críticas** y volumen esperado.
5. **Revisar** con datos de prueba: inserciones imposibles, duplicados, reportes típicos.

### Mini-ejercicio: tabla desnormalizada

Antes de normalizar, una única hoja “de Excel en base de datos” mezcla todo:

| id_linea | cliente | email | ciudad | zona_envio | id_pedido | fecha | sku | producto | cantidad | precio_lista |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Ana Ruiz | ana@ej.com | Monterrey | Norte | 9001 | 2026-03-01 | A12 | Teclado | 2 | 450.00 |
| 2 | Ana Ruiz | ana@ej.com | Monterrey | Norte | 9001 | 2026-03-01 | B07 | Mouse | 1 | 199.00 |
| 3 | Luis Díaz | luis@ej.com | CDMX | Centro | 9002 | 2026-03-02 | A12 | Teclado | 1 | 450.00 |

**Problemas visibles:**

- **Inserción**: no puedes registrar un producto nuevo hasta que alguien lo compre.
- **Actualización**: si `zona_envio` cambia para Monterrey, hay que tocar muchas filas.
- **Borrado**: borrar la última línea de un pedido puede borrar indirectamente datos del cliente en la misma fila.

El resto de la guía descompone esta tabla hasta un diseño estable y explica cuándo hace falta 4NF y 5NF.

## Normalización

La normalización **reduce redundancia** y **protege la integridad** mediante descomposición en tablas. Cada forma normal añade una regla sobre dependencias entre atributos.

Convención: **1NF ⊂ 2NF ⊂ 3NF** en la práctica diaria. La **4NF** y **5NF** atienden casos donde las dependencias no son solo funcionales.

### Primera forma normal (1NF)

**Definición.** Todos los atributos contienen **valores atómicos** (un solo valor por celda) y no hay grupos repetidos en la misma fila.

**Problema que evita.** Listas embebidas y columnas duplicadas que impiden consultas simples y fuerzan actualizaciones masivas.

**Antes** (cliente con dos teléfonos en columnas):

| id_cliente | nombre | telefono1 | telefono2 |
| --- | --- | --- | --- |
| 10 | Ana Ruiz | 8115550101 | 8115550199 |

**Después**:

| id_cliente | nombre |
| --- | --- |
| 10 | Ana Ruiz |

| id_cliente | telefono |
| --- | --- |
| 10 | 8115550101 |
| 10 | 8115550199 |

**Regla práctica.** Si nombras columnas con sufijos numéricos (`_1`, `_2`), casi seguro falta una tabla hija.

### Segunda forma normal (2NF)

**Definición.** Está en 1NF y **ningún atributo no clave depende de una parte de una clave primaria compuesta** (no hay dependencias parciales respecto a la PK).

**Problema que evita.** Datos duplicados cuando la misma clave parcial se repite en varias filas.

**Antes** (`linea_pedido` con descripción del producto redundante; PK `(id_pedido, num_linea)` pero `descripcion_producto` solo depende de `id_producto` si lo mezclas en la misma tabla ancha):

| id_pedido | num_linea | id_producto | descripcion_producto | cantidad |
| --- | --- | --- | --- | --- |
| 9001 | 1 | 501 | Teclado | 2 |
| 9002 | 1 | 501 | Teclado | 1 |

`descripcion_producto` depende de `id_producto`, no de la PK completa de la línea.

**Después**. `producto(id_producto, descripcion, ...)` y en `linea_pedido` solo `id_producto` + atributos que dependen de la línea completa (`cantidad`, `precio_unitario`).

**Regla práctica.** Con PK compuesta, revisa cada columna no clave: ¿de qué subconjunto de la PK depende?

### Tercera forma normal (3NF)

**Definición.** Está en 2NF y **ningún atributo no clave depende de otro atributo no clave** (no hay dependencias transitivas respecto a la PK).

**Problema que evita.** Anomalías al cambiar datos derivados (zona de envío derivada de ciudad guardada en la fila del cliente mezclada con pedido).

**Antes** (`cliente` con ciudad y zona duplicando regla de negocio transitiva):

| id_cliente | nombre | ciudad | zona_envio |
| --- | --- | --- | --- |
| 10 | Ana Ruiz | Monterrey | Norte |

Aquí `zona_envio` depende de `ciudad`, no directamente de `id_cliente`.

**Después**:

| id_ciudad | nombre | zona_envio |
| --- | --- | --- |
| 1 | Monterrey | Norte |

| id_cliente | nombre | id_ciudad |
| --- | --- | --- |
| 10 | Ana Ruiz | 1 |

**Regla práctica.** En OLTP, **3NF es el objetivo habitual** para tablas de transacción. Parar aquí es razonable si no hay dependencias multivaluadas ni ternarias problemáticas.

### Nota: forma normal de Boyce–Codd (BCNF)

**Idea breve.** Toda dependencia funcional determinante es una **clave candidata**. Cubre casos donde 3NF permite determinantes que no son PK.

**Ejemplo esquemático.** Profesor–Asignatura–Aula: cada profesor solo dicta una asignatura, cada asignatura tiene una sola aula fija, pero un profesor puede compartir aula con otro en otra asignatura. La dependencia `asignatura → aula` hace que la PK candidata original no sea la única determinante. La descomposición en BCNF separa `asignatura(aula)` de la inscripción.

No sustituye 4NF/5NF; cierra huecos de dependencias funcionales antes de abordar dependencias multivaluadas.

### Cuarta forma normal (4NF)

**Definición.** Está en BCNF y **no hay dependencias multivaluadas independientes** (MVD) en la misma tabla que no sean consecuencia de la clave.

**Problema que evita.** Combinaciones falsas al mezclar dos listas independientes en un solo producto cartesiano.

**Antes** (`cliente` con teléfonos e intereses en una tabla con filas que multiplican combinaciones):

| id_cliente | telefono | categoria_interes |
| --- | --- | --- |
| 10 | 811… | Electrónica |
| 10 | 811… | Deportes |
| 10 | 844… | Electrónica |
| 10 | 844… | Deportes |

Teléfono e interés no dependen uno del otro; juntos generan **4 filas** para 2 teléfonos y 2 intereses.

**Después**:

- `cliente_telefono(id_cliente, telefono)`
- `cliente_interes(id_cliente, categoria_interes)`

**Regla práctica.** Si dos listas “multi valor” viven en la misma tabla y cada cambio en una lista obliga a tocar muchas filas de la otra, separa en 4NF.

### Quinta forma normal (5NF)

**Definición.** Está en 4NF y **no puede descomponerse** en tablas más pequeñas sin **pérdida de información** ni generar **tuples espurios** al recomponer solo con joins en pares. Relacionado con **dependencias de reunión** (join dependencies).

**Problema que evita.** Reconstruir una relación ternaria válida a partir de proyecciones en pares que admiten combinaciones que el negocio **nunca vendió**.

**Ejemplo** (suministro por región): un proveedor solo suministra ciertos productos y opera en ciertas regiones, pero **no todo producto en toda región** ni **todo par proveedor–producto en toda región**.

Relación ternaria legal `suministro(id_proveedor, id_producto, id_region)`:

| id_proveedor | id_producto | id_region |
| --- | --- | --- |
| P1 | PR1 | Norte |
| P1 | PR2 | Norte |
| P2 | PR1 | Sur |

Si divides solo en pares `proveedor_producto`, `proveedor_region`, `producto_region` y haces join natural, aparecen tríos como `(P2, PR2, Norte)` que **no existían** en la terna original.

**Después**. Mantener la tabla ternaria (o una descomposición que respete la join dependency demostrada). En la práctica, 5NF aparece en catálogos de restricciones y reglas de compatibilidad, no en cada CRUD.

**Regla práctica.** Considera 5NF cuando el negocio define **reglas de compatibilidad de tres o más dimensiones** que no se deducen de pares.

### Resumen de formas normales

| FN | Regla en una frase | Síntoma si falla |
| --- | --- | --- |
| 1NF | Valores atómicos, sin listas en columnas | `telefono1`, `telefono2` |
| 2NF | Sin dependencia parcial de PK compuesta | Datos de producto en cada línea duplicados |
| 3NF | Sin dependencia transitiva entre no claves | `zona_envio` repetida por cliente sin `ciudad` |
| 4NF | Sin MVD independientes mezcladas | Explosión de filas teléfono × interés |
| 5NF | Join sin espurios en reglas ternarias | Join de pares inventa combinaciones ilegales |

## Índices

Un **índice** es una estructura auxiliar (habitualmente **B-árbol** en PostgreSQL y SQL Server) que acelera búsqueda por clave a costa de **espacio** y **mantenimiento en escrituras**.

### Idea general

| Sin índice adecuado | Con índice adecuado |
| --- | --- |
| Escaneo secuencial de muchas filas | Búsqueda por clave + lectura de heap/cluster |
| JOIN costosos | Nested loop o merge con pocas filas |

La PK casi siempre crea índice. El resto se diseña con **consultas reales** (`EXPLAIN`, planes de ejecución, cargas de trabajo).

### PK, clustered y heap

| Motor | Comportamiento típico de la PK |
| --- | --- |
| **SQL Server** | La PK suele ser **clustered** (datos ordenados por esa clave salvo que indiques lo contrario) |
| **PostgreSQL** | Tabla **heap**; la PK crea índice **B-tree** aparte; no hay clustered por defecto (índices CLUSTER opcionales) |

No confundas “índice clustered” con “índice primario”: en SQL Server son decisiones ligadas por defecto; en PostgreSQL son conceptos separados.

### Tipos útiles

| Tipo | Uso |
| --- | --- |
| **Secundario / nonclustered** | Acelerar filtros y JOINs que no son la PK |
| **Compuesto** | Consultas con varias columnas en `WHERE` / `ORDER BY`; **orden importa** (más selectiva primero, o columna de igualdad antes de rango) |
| **Único** | Garantizar unicidad (`email`, `sku`) además de PK |
| **Parcial / filtrado** | Índice solo en subconjunto (`WHERE estado = 'ABIERTO'`) |
| **Covering** | Incluir columnas extra para evitar ir a la tabla (SQL Server `INCLUDE`; PostgreSQL puede usar **index-only scan** si el índice cubre columnas) |

### Cuándo indexar FKs

Indexa la columna FK del **lado hijo** si:

- Haces JOIN frecuente padre ← hijo.
- El padre se borra o actualiza y el motor debe validar hijos.
- Generas reportes por `id_cliente`, `id_pedido`, etc.

La FK **no crea índice automáticamente** en PostgreSQL ni en SQL Server (salvo casos especiales en SQL Server con ciertas PK); conviene crearlo explícitamente.

### Cuándo no indexar

- Tablas muy pequeñas donde el planificador prefiere secuencial.
- Columnas de **baja selectividad** (`estado` con dos valores) sin predicado combinado.
- Demasiados índices en tablas **muy actualizadas** (cada `INSERT`/`UPDATE` mantiene todos los índices).
- Índices **duplicados** o casi iguales (`(a,b)` hace redundante uno solo en `(a)` para muchas consultas).

### Ejemplos alineados al modelo de pedidos

**Búsqueda de cliente por email** (único):

```sql
CREATE UNIQUE INDEX ix_cliente_email ON cliente (email);
```

**Listado de pedidos de un cliente por fecha**:

```sql
CREATE INDEX ix_pedido_cliente_fecha ON pedido (id_cliente, fecha_pedido DESC);
```

**Líneas de un pedido** (FK `id_pedido`; la PK compuesta ya indexa por `(id_pedido, num_linea)` en la mayoría de motores):

```sql
-- Solo si consultas solo por producto sin pedido:
CREATE INDEX ix_linea_producto ON linea_pedido (id_producto);
```

**En PostgreSQL** — índice parcial en pedidos abiertos:

```sql
CREATE INDEX ix_pedido_abierto_cliente
  ON pedido (id_cliente, fecha_pedido)
  WHERE estado IN ('BORRADOR', 'PAGADO');
```

**En SQL Server** — índice covering para un listado de líneas con precio:

```sql
CREATE INDEX ix_linea_pedido_cover
  ON linea_pedido (id_pedido, num_linea)
  INCLUDE (id_producto, cantidad, precio_unitario);
```

Valida siempre con el plan de ejecución y estadísticas actualizadas; un índice mal elegido puede empeorar cargas batch.

## Checklist antes de producción

- [ ] Diagrama conceptual validado con negocio (entidades y cardinalidades).
- [ ] Modelo lógico en al menos 3NF salvo decisión documentada de desnormalizar.
- [ ] PK y unicidad de negocio (`UNIQUE`) definidas.
- [ ] FKs con acción de borrado coherente con auditoría y RGPD/retención.
- [ ] CHECK y `NOT NULL` donde el dominio lo exige.
- [ ] Índices derivados de consultas y SLAs, no “por si acaso”.
- [ ] Nombres consistentes (`snake_case` o convención del equipo).
- [ ] Script de migración versionado y reversible en staging.
- [ ] Datos de prueba que cubran inserción, borrado y reportes críticos.

## Antipatrones frecuentes

| Antipatrón | Por qué duele | Qué hacer |
| --- | --- | --- |
| **Tabla única** para todo el dominio | Anomalías y reportes frágiles | Normalizar hasta 3NF; 4NF/5NF si aplica |
| **Clave “numérica” sin unicidad real** | Duplicados lógicos | `UNIQUE` en claves naturales de negocio |
| **Guardar CSV en una columna** | Rompe 1NF y consultas | Tabla hija o tipo JSON solo si el motor y el acceso lo justifican |
| **Sobre-normalizar** sin carga de lectura | Muchos JOIN en reporting | Vistas materializadas o capa analítica aparte (OLTP vs OLAP) |
| **Índice en cada columna** | Escrituras lentas y mantenimiento | Medir; un índice compuesto bien ordenado suele bastar |
| **Ignorar histórico** | Precios y estados cambian | Atributos de momento en línea o tabla de auditoría |

## Contraste breve con modelado dimensional

El modelo **relacional normalizado** de esta guía sirve para **transacciones** (pedidos, pagos, inventario operativo). El modelo **dimensional** (estrella, Kimball) sirve para **analítica** y BI: hechos y dimensiones desnormalizados a propósito. No mezcles ambos en la misma capa sin una estrategia medallón o ETL que derive un mart de negocio desde el OLTP normalizado.

## Referencias de herramientas

Puedes dibujar ER con draw.io, dbdiagram.io, Data Modeler del vendor o extensiones de IDE; la notación importa menos que **acordar cardinalidades y nombres** con el equipo. Las fuentes PlantUML de las figuras viven en [diagramas/uml](../diagramas/uml/) y se pueden regenerar con el JAR de PlantUML del repositorio (`tools/plantuml.jar`), igual que la guía de arquitectura bancaria.

## Glosario

| Término | En este documento |
| --- | --- |
| Modelo de datos | Vocabulario y reglas: qué existe y cómo se relaciona. |
| Esquema | Tablas, columnas, tipos, claves e índices en un SGBD. |
| SGBD | Motor que almacena, valida y ejecuta SQL. Aquí, PostgreSQL o SQL Server. |
| Modelo conceptual | Entidades, relaciones y cardinalidades, sin tipos ni índices. |
| Modelo lógico | Tablas, PK, FK, UNIQUE y CHECK. |
| Modelo físico | DDL, tipos del motor, índices y acciones de borrado. |
| Entidad | Conjunto de instancias con identidad propia. En el caso, Cliente o Pedido. |
| Atributo | Propiedad de una entidad o columna de una tabla. |
| Relación | Vínculo entre entidades, con cardinalidad mínima y máxima. |
| Cardinalidad | Cuántas instancias de un lado se enlazan con el otro. |
| Pata de cuervo | Notación ER de las figuras: `1`, `0..*`, `1..*`. |
| Chen | Notación ER con entidades en rectángulo y relaciones en rombo. |
| PK | Clave primaria: identifica cada fila de la tabla. |
| FK | Clave foránea: apunta a la PK de otra tabla. |
| Clave sustituta | Identificador artificial. Aquí, las columnas `id_*`. |
| Clave natural | Identificador de negocio. Aquí, `email` o `sku`. |
| Tabla asociativa | Tabla que resuelve un N:M. Aquí, `linea_pedido`. |
| 1NF | Valores atómicos: un solo valor por celda, sin listas. |
| 2NF | Está en 1NF y no hay dependencia parcial de una PK compuesta. |
| 3NF | Está en 2NF y no hay dependencia transitiva entre atributos no clave. |
| BCNF | Toda dependencia funcional determinante es clave candidata. |
| 4NF | Sin dependencias multivaluadas independientes en la misma tabla. |
| 5NF | La reunión de proyecciones no inventa filas que el negocio no admite. |
| Dependencia funcional | Un atributo determina el valor de otro. |
| MVD | Dependencia multivaluada: una clave determina un conjunto de valores. |
| Índice | Estructura auxiliar que acelera la búsqueda por clave. |
| B-árbol | Estructura habitual de los índices en PostgreSQL y SQL Server. |
| Clustered | En SQL Server, los datos de la tabla quedan ordenados por esa clave. |
| Heap | En PostgreSQL, la tabla no queda ordenada por la PK. |
| Índice compuesto | Índice sobre varias columnas. El orden de las columnas importa. |
| Índice parcial | Índice solo sobre un subconjunto de filas, con `WHERE`. |
| Covering | Índice que incluye columnas extra para no leer la tabla. En SQL Server, `INCLUDE`. |
| DDL | Sentencias que crean o alteran el esquema, como `CREATE TABLE`. |
| OLTP | Carga transaccional: pedidos, pagos e inventario operativo. |
| OLAP | Carga analítica: hechos y dimensiones para BI. |
| Normalización | Descomponer tablas para reducir redundancia y proteger la integridad. |