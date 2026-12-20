---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Datos · OLAP</p>
<p class="portada-titulo">OLAP, data warehouse<br>y data lake</p>
<p class="portada-caso">Del sistema operativo al análisis</p>
<div class="portada-capas">
<p><span>Lake</span>Historia y detalle</p>
<p><span>Warehouse</span>Estrella de negocio</p>
<p><span>OLAP</span>Consulta y BI</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo usar OLAP para diseñar un data warehouse y un data lake: diferencia con OLTP, esquemas en estrella y en copo de nieve, capas del lake y el camino de creación de cada pieza.</p>
<ul class="portada-lista">
<li>OLTP frente a OLAP</li>
<li>Estrella y copo de nieve</li>
<li>Lake medallón y warehouse de consumo</li>
</ul>
<p class="portada-nota">Documento didáctico. El sistema de pedidos y los nombres de tabla son ficticios.</p>
</div>
</section>

# OLAP para data warehouse y data lake

**OLAP** (procesamiento analítico en línea) es la forma de consultar datos para responder preguntas de negocio: cuánto se vendió, en qué zona, con qué producto, comparado con el mes anterior. No registra el pedido. Lee historia ya ocurrida y la agrega.

Este texto cubre qué es OLAP, en qué se distingue de OLTP, cómo se crea un **data warehouse** dimensional y cómo se crea un **data lake** que alimente ese almacén. El hilo conductor es el mismo sistema de pedidos de la guía de modelado ER. La migración concreta en Azure, con ADF y elastic pool, está en la guía medallón. Quedan fuera el tuning de un motor columnar concreto, el diseño de un cubo propietario y el gobierno corporativo completo.

## Cómo usar esta guía

Orden recomendado:

1. OLTP y OLAP: dos cargas, dos modelos.
2. Qué es un data warehouse y qué es un data lake.
3. El flujo que une origen, lake, warehouse y consumo.
4. El modelo dimensional: estrella y copo de nieve.
5. Cómo crear el warehouse y cómo crear el lake.
6. Carga, calidad, consumo y antipatrones.
7. Glosario.

## OLTP y OLAP

Un sistema **OLTP** atiende transacciones: alta de un pedido, cobro, cambio de stock. Escribe filas concretas, con integridad inmediata. El modelo habitual es relacional normalizado, el de la guía ER.

Un sistema **OLAP** atiende análisis: sumas, cortes por dimensión, series de tiempo, comparaciones. Lee muchas filas y devuelve pocos números. El modelo habitual es dimensional: hechos y dimensiones, desnormalizados a propósito.

| Pregunta | OLTP | OLAP |
| --- | --- | --- |
| ¿Qué acaba de pasar? | Registrar el pedido 9001. | No es su trabajo. |
| ¿Cuánto vendimos en marzo? | Recorrería el operativo y lo frenaría. | Suma el hecho de venta por mes. |
| Modelo | 3NF, PK, FK, pocas columnas por tabla. | Estrella, claves sustitutas, dimensiones anchas. |
| Escritura | Muchas, cortas, concurrentes. | Cargas por lote o micro-lote. |
| Lectura | Por clave: un cliente, un pedido. | Por rango: un mes, una zona, una categoría. |
| Historia | El estado actual, a veces con auditoría. | El estado en cada momento que importa al análisis. |

Mezclar las dos cargas en la misma base normalizada obliga al reporte a reconstruir el negocio con muchos `JOIN` y compite con el cajero que cobra. OLAP pide una copia preparada para leer.

Hay tres motores clásicos de OLAP. **ROLAP** calcula sobre tablas relacionales. **MOLAP** guarda cubos preagregados. **HOLAP** combina ambos. En un warehouse SQL actual, el consumo más frecuente es ROLAP: la herramienta de BI lanza SQL contra la estrella. El cubo sigue existiendo en algunas plataformas, pero el contrato de datos sigue siendo el modelo dimensional.

## Data warehouse y data lake

Un **data warehouse** es un almacén orientado al análisis. Integra fuentes, guarda historia y publica un modelo estable para BI. El negocio pregunta con nombres acordados: cliente, producto, fecha, importe. El warehouse responde con esas mismas palabras.

Un **data lake** es un repositorio que guarda datos en su forma original o poco transformada: CSV, JSON, Parquet, logs, CDC. Prioriza conservar el detalle y poder reprocesar. El esquema se aplica al leer, no siempre al escribir.

Un **lakehouse** junta las dos ideas: archivos abiertos en el lake, con tablas, transacciones y un modelo de consumo encima. En esta guía el lake guarda Bronze y Silver; el warehouse publica Gold. Esa separación basta para diseñar. El lakehouse es una implementación posible de esa misma idea, no un tercer problema distinto.

| Pieza | Pregunta que responde | Contenido típico |
| --- | --- | --- |
| Data lake | ¿Qué llegó y cómo lo dejo usable sin perder el original? | Archivos, particiones, Bronze y Silver. |
| Data warehouse | ¿Qué mide el negocio y con qué ejes? | Hechos, dimensiones, agregados Gold. |
| Capa OLAP | ¿Cómo corto, filtro y comparo esas medidas? | Cubos, modelos semánticos, SQL de BI. |

El lake no sustituye al warehouse. Un analista puede explorar Silver. Un tablero de dirección necesita Gold: grano fijo, dimensiones conformes y cifras que no cambian de definición entre reportes.

## Flujo de creación

El camino habitual, reducido a este tema, es este:

1. Los sistemas OLTP producen pedidos, clientes y productos.
2. Una zona de **landing** recibe archivos o cambios (CDC).
3. El lake guarda **Bronze** inmutable, con linaje.
4. **Silver** limpia, tipa y conforma claves.
5. El warehouse carga **Gold** en estrella.
6. OLAP consume Gold. Ciencia de datos puede leer Silver.

<figure class="apaisada">
<img src="../diagramas/export/olap-flujo.svg" alt="Flujo desde sistemas OLTP hasta el consumo OLAP">
<figcaption>Figura 1. Flujo OLAP. Landing recibe; el lake conserva y limpia; el warehouse publica la estrella. Fuente editable: <code>diagramas/uml/olap-flujo.puml</code>.</figcaption>
</figure>

**ETL** extrae, transforma y carga: la transformación ocurre antes de entrar al almacén de consumo. **ELT** extrae, carga y transforma: el dato aterriza primero y el motor de destino aplica las reglas. En un lake, ELT es habitual: Bronze guarda lo llegado y Silver o Gold transforman después. En un warehouse clásico, ETL sigue siendo válido cuando el origen no debe verse crudo.

La carga puede ser **completa** (se reemplaza el corte) o **incremental** (solo lo nuevo o cambiado). La incremental pide una marca de agua: fecha de modificación, `batch_id` o LSN del CDC. Sin esa marca, cada corrida duplica o pierde filas.

## Modelo dimensional

Kimball organiza el warehouse en **hechos** y **dimensiones**. El hecho es el evento medible. La dimensión es el eje por el que se corta ese evento.

El **grano** es la pregunta más importante del hecho: ¿qué representa una fila? En el caso de pedidos, una fila de `hecho_venta` es una línea de pedido. No es el pedido entero, porque un pedido mezcla productos. No es el producto, porque el producto no es el evento de venta.

Las medidas del hecho son numéricas y, cuando se puede, **aditivas**: `cantidad`, `importe`, `costo` se pueden sumar por cualquier dimensión. Un porcentaje o un precio unitario no se suman: se recalculan.

Las dimensiones llevan atributos descriptivos. `dim_fecha` tiene año, mes y día de la semana. `dim_producto` tiene categoría. El analista filtra por esos atributos; no necesita conocer el `sku` interno del OLTP.

La **clave sustituta** (`sk_*`) aísla el warehouse del identificador operativo. Si el origen reutiliza un `id_cliente` o cambia de sistema, la dimensión puede conservar su propia clave y el hecho no se reescribe.

El mismo hecho admite dos formas de dibujar las dimensiones: **estrella** y **copo de nieve**. Las dos sirven a OLAP. Cambia cuántas tablas hay que unir para llegar a un atributo.

### Esquema en estrella

En la **estrella**, cada dimensión es una sola tabla ancha. `dim_producto` guarda `sku`, `descripcion`, `categoria` y `familia` juntos. `dim_ciudad` guarda `ciudad` y `zona_envio` juntos. El hecho solo conoce las claves sustitutas de esas tablas.

La jerarquía queda dentro de la dimensión. Para pasar de producto a categoría, o de ciudad a zona, no hace falta otra tabla. El SQL de BI une el hecho con cuatro dimensiones y agrupa.

<figure class="apaisada">
<img src="../diagramas/export/olap-estrella.svg" alt="Esquema en estrella del hecho de venta">
<figcaption>Figura 2. Estrella de ventas. El hecho ocupa el centro; fecha, cliente, producto y ciudad son tablas anchas, con la jerarquía dentro. Fuente editable: <code>diagramas/uml/olap-estrella.puml</code>.</figcaption>
</figure>

La estrella **desnormaliza a propósito**. La categoría se repite en cada producto de esa categoría. A cambio, la consulta es corta y el modelo semántico de BI se entiende sin seguir una cadena de claves.

Usa estrella cuando Gold es la capa de consumo, cuando las jerarquías caben en la dimensión y cuando el equipo de BI necesita un contrato estable. Es el punto de partida de este warehouse.

### Esquema en copo de nieve

En el **copo de nieve**, cada jerarquía se parte en tablas normalizadas. El producto apunta a una categoría; la categoría apunta a una familia. El cliente apunta a un segmento. La ciudad apunta a una zona. El hecho sigue en el centro, pero para llegar a `familia` hay que atravesar producto y categoría.

<figure class="apaisada">
<img src="../diagramas/export/olap-copo.svg" alt="Esquema en copo de nieve del hecho de venta">
<figcaption>Figura 3. Copo de nieve de ventas. El hecho sigue en el centro; cliente, producto y ciudad se abren en tablas de jerarquía. Fuente editable: <code>diagramas/uml/olap-copo.puml</code>.</figcaption>
</figure>

El copo **acerca la dimensión al modelo lógico** de la guía ER: menos texto repetido y una fila por categoría o por zona. El costo lo paga la consulta: más `JOIN`, más claves y un diagrama más difícil de leer para negocio.

Usa copo cuando la jerarquía es profunda y se comparte fuera del hecho, cuando el espacio o el mantenimiento de un atributo repetido sí importan, o cuando Silver ya publica esas entidades y Gold solo las referencia. No uses copo solo porque el OLTP estaba en 3NF.

DDL de las ramas que la estrella dejaba dentro de la dimensión:

```sql
CREATE TABLE dim_segmento (
  sk_segmento INT PRIMARY KEY,
  segmento    VARCHAR(40) NOT NULL
);

CREATE TABLE dim_cliente (
  sk_cliente  INT PRIMARY KEY,
  id_cliente  BIGINT       NOT NULL,
  nombre      VARCHAR(120) NOT NULL,
  sk_segmento INT          NOT NULL
);

CREATE TABLE dim_familia (
  sk_familia  INT PRIMARY KEY,
  familia     VARCHAR(80) NOT NULL
);

CREATE TABLE dim_categoria (
  sk_categoria INT PRIMARY KEY,
  categoria    VARCHAR(80) NOT NULL,
  sk_familia   INT         NOT NULL
);

CREATE TABLE dim_producto (
  sk_producto  INT PRIMARY KEY,
  sku          VARCHAR(32)  NOT NULL,
  descripcion  VARCHAR(200) NOT NULL,
  sk_categoria INT          NOT NULL
);

CREATE TABLE dim_zona (
  sk_zona    INT PRIMARY KEY,
  zona_envio VARCHAR(40) NOT NULL
);

CREATE TABLE dim_ciudad (
  sk_ciudad INT PRIMARY KEY,
  ciudad    VARCHAR(80) NOT NULL,
  sk_zona   INT         NOT NULL
);
```

La misma pregunta de venta por categoría, en copo, añade un `JOIN`:

```sql
SELECT
  f.anio,
  f.mes,
  c.categoria,
  SUM(v.importe) AS venta
FROM hecho_venta AS v
JOIN dim_fecha AS f ON f.sk_fecha = v.sk_fecha
JOIN dim_producto AS p ON p.sk_producto = v.sk_producto
JOIN dim_categoria AS c ON c.sk_categoria = p.sk_categoria
WHERE f.anio = 2026
GROUP BY f.anio, f.mes, c.categoria
ORDER BY f.anio, f.mes, c.categoria;
```

Si el reporte pide familia, el copo añade otro `JOIN` a `dim_familia`. En la estrella, `familia` ya es una columna de `dim_producto`.

### Estrella frente a copo de nieve

| Criterio | Estrella | Copo de nieve |
| --- | --- | --- |
| Tablas por eje | Una dimensión ancha. | Varias tablas de jerarquía. |
| `JOIN` de un corte típico | Hecho + dimensión. | Hecho + cada nivel de la jerarquía. |
| Redundancia | La categoría se repite en cada producto. | La categoría vive en una sola fila. |
| Lectura de negocio | El diagrama se parece a la pregunta. | Hay que seguir la cadena de claves. |
| SCD de un atributo alto | Se actualiza en la dimensión ancha. | Se actualiza en la tabla del nivel. |
| Espacio | Mayor, casi nunca decisivo. | Menor. |
| Capa recomendada | Gold de consumo y BI. | Silver, o Gold si la jerarquía es profunda. |

Las dos formas pueden convivir. Un diseño habitual es **estrella híbrida**: `dim_fecha` y `dim_cliente` anchas, y `dim_producto` en copo porque familia, categoría y producto ya existen como entidades mantenidas. El hecho no cambia. Cambia solo cómo se llega al atributo.

La herramienta de BI puede aplanar el copo en una vista de estrella. El almacén guarda la jerarquía normalizada; el consumo ve columnas `categoria` y `familia` como si fueran de la dimensión. Esa vista es Gold de lectura. No sustituye declarar el grano ni las claves.

Una dimensión **conforme** se comparte entre hechos, en estrella o en copo. `dim_fecha` sirve a ventas y a devoluciones. Si cada mart inventa su propia fecha, o su propia jerarquía de producto, los reportes dejan de cuadrar.

### Cambios lentos

Un cliente cambia de segmento. El análisis histórico tiene que decidir si las ventas viejas siguen con el segmento de entonces.

| Tipo | Qué hace | Cuándo usarlo |
| --- | --- | --- |
| SCD 1 | Sobrescribe el atributo. | El valor anterior no importa. |
| SCD 2 | Cierra la fila vigente y abre otra con nueva `sk_*`. | Hay que reportar el valor que tenía en la fecha del hecho. |
| SCD 3 | Guarda el valor actual y el anterior en columnas. | Solo importa un cambio, no toda la historia. |

SCD 2 es el patrón habitual cuando el negocio pregunta “ventas por segmento en marzo” y el segmento de un cliente cambió en abril. El hecho apunta a la `sk_cliente` vigente en la fecha de la venta.

## Crear el data warehouse

Crear el warehouse es publicar un modelo de consumo, no copiar el OLTP tabla a tabla.

1. **Elegir el proceso de negocio.** Aquí, la venta por línea de pedido.
2. **Declarar el grano.** Una fila por línea.
3. **Elegir las dimensiones.** Fecha, cliente, producto, ciudad.
4. **Elegir la forma.** Estrella para el consumo; copo solo en la jerarquía que lo justifique.
5. **Elegir las medidas.** Cantidad, importe, costo.
6. **Diseñar las claves.** Sustitutas en dimensiones; el hecho guarda esas claves y el identificador degenerado del pedido si hace falta rastrear el origen.
7. **Definir la historia.** SCD 1 o SCD 2 por atributo.
8. **Cargar desde Silver**, no desde el CSV crudo.
9. **Publicar** tablas o vistas con nombres de negocio y permisos de lectura.

DDL mínimo de la estrella:

```sql
CREATE TABLE dim_fecha (
  sk_fecha     INT PRIMARY KEY,
  fecha        DATE        NOT NULL,
  anio         SMALLINT    NOT NULL,
  mes          SMALLINT    NOT NULL,
  dia_semana   VARCHAR(12) NOT NULL
);

CREATE TABLE dim_cliente (
  sk_cliente   INT PRIMARY KEY,
  id_cliente   BIGINT      NOT NULL,
  nombre       VARCHAR(120) NOT NULL,
  segmento     VARCHAR(40)  NOT NULL,
  vigente_desde DATE       NOT NULL,
  vigente_hasta DATE,
  es_vigente   BOOLEAN     NOT NULL
);

CREATE TABLE dim_producto (
  sk_producto  INT PRIMARY KEY,
  sku          VARCHAR(32)  NOT NULL,
  descripcion  VARCHAR(200) NOT NULL,
  categoria    VARCHAR(80)  NOT NULL,
  familia      VARCHAR(80)  NOT NULL
);

CREATE TABLE dim_ciudad (
  sk_ciudad    INT PRIMARY KEY,
  ciudad       VARCHAR(80)  NOT NULL,
  zona_envio   VARCHAR(40)  NOT NULL
);

CREATE TABLE hecho_venta (
  sk_fecha     INT NOT NULL,
  sk_cliente   INT NOT NULL,
  sk_producto  INT NOT NULL,
  sk_ciudad    INT NOT NULL,
  id_pedido    BIGINT NOT NULL,
  num_linea    SMALLINT NOT NULL,
  cantidad     DECIMAL(10,3) NOT NULL,
  importe      DECIMAL(12,2) NOT NULL,
  costo        DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_pedido, num_linea)
);
```

`id_pedido` y `num_linea` son dimensiones degeneradas: identifican el origen y no merecen tabla propia. El grano queda protegido por esa PK. `BOOLEAN` es de PostgreSQL; en SQL Server el equivalente habitual es `BIT`. El `MERGE` de más abajo es T-SQL y SQL estándar; en PostgreSQL el mismo efecto se escribe con `INSERT ... ON CONFLICT`.

Una consulta OLAP típica no recorre el operativo. Agrupa el hecho:

```sql
SELECT
  f.anio,
  f.mes,
  p.categoria,
  SUM(v.importe) AS venta,
  SUM(v.importe) - SUM(v.costo) AS margen
FROM hecho_venta AS v
JOIN dim_fecha AS f ON f.sk_fecha = v.sk_fecha
JOIN dim_producto AS p ON p.sk_producto = v.sk_producto
WHERE f.anio = 2026
GROUP BY f.anio, f.mes, p.categoria
ORDER BY f.anio, f.mes, p.categoria;
```

El warehouse puede vivir en un motor relacional (PostgreSQL, SQL Server, Azure SQL) o en un motor columnar. Lo que no cambia es el contrato: grano, dimensiones y medidas. Los índices del operativo no se copian tal cual. En OLAP pesan más el particionado por fecha, las estadísticas y, si el motor lo ofrece, el almacenamiento columnar.

Un **data mart** es un recorte del warehouse para un área: ventas, inventario, cobranza. Varios marts que comparten dimensiones conformes forman el warehouse. Un mart aislado, con su propia definición de cliente, es un silo.

## Crear el data lake

Crear el lake es decidir zonas, formato, partición y linaje. El lake no nace como “una carpeta para todo”.

1. **Landing.** El origen deposita archivos o el CDC escribe cambios. Landing no es Bronze: el socio todavía considera suyo ese archivo.
2. **Bronze.** Copia gobernada, inmutable por lote, con `_source_path`, `_loaded_at_utc` y `batch_id`. Formato habitual: Parquet.
3. **Silver.** Tipos corregidos, duplicados resueltos, claves naturales alineadas, nulos tratados. Es la capa que otros procesos pueden reutilizar.
4. **Partición.** Casi siempre por fecha de evento o de llegada: `anio=2026/mes=03`. Evita leer el lake entero para un mes.
5. **Catálogo.** Cada tabla Silver tiene dueño, grano y regla de calidad. Sin catálogo, el lake se vuelve un pantano.
6. **Retención.** Bronze se guarda el tiempo que haga falta para reprocesar y auditar. Landing puede vaciarse cuando Bronze confirma el lote.

Convención de rutas del caso:

```text
landing/pedidos/2026/03/01/pedidos.csv
bronze/pedidos/anio=2026/mes=03/lote=20260301T0200/
silver/linea_pedido/anio=2026/mes=03/
gold/hecho_venta/
```

Bronze no corrige el negocio. Si el CSV trae `cantidad` como texto, Bronze lo conserva y anota el lote. Silver convierte el tipo y rechaza o aparta la fila inválida. Gold solo ve líneas que ya pasaron esa regla.

El lake admite datos que el warehouse no quiere en el hecho: el JSON original del pedido, el log de la pasarela, el evento de clic. Esos datos sirven a reproceso, auditoría y ciencia de datos. El tablero de margen no los lee.

**Esquema al leer** significa que un archivo puede aterrizar sin el modelo final. Eso no autoriza a no documentar el esquema. Silver sí declara columnas y tipos. Gold sí declara el grano.

## Carga hacia Gold

La carga de Gold lee Silver, no landing.

1. Cargar o actualizar dimensiones. Un cliente nuevo abre fila. Un cambio SCD 2 cierra la vigente y abre otra.
2. Resolver las `sk_*` de cada línea Silver contra las dimensiones vigentes en la fecha del hecho.
3. Insertar o fusionar el hecho por el grano `(id_pedido, num_linea)`.
4. Reconciliar: conteo de líneas Silver frente a filas del hecho, suma de importes frente al origen.
5. Publicar la fecha de corte. El tablero muestra hasta qué momento está completo el día.

Una fusión incremental del hecho, en SQL genérico:

```sql
MERGE INTO hecho_venta AS d
USING silver_linea_resuelta AS s
  ON d.id_pedido = s.id_pedido
 AND d.num_linea = s.num_linea
WHEN MATCHED THEN
  UPDATE SET
    cantidad = s.cantidad,
    importe = s.importe,
    costo = s.costo
WHEN NOT MATCHED THEN
  INSERT (
    sk_fecha, sk_cliente, sk_producto, sk_ciudad,
    id_pedido, num_linea, cantidad, importe, costo
  )
  VALUES (
    s.sk_fecha, s.sk_cliente, s.sk_producto, s.sk_ciudad,
    s.id_pedido, s.num_linea, s.cantidad, s.importe, s.costo
  );
```

Si una línea no encuentra dimensión, no se inventa la clave. Se aparta a una tabla de rechazo y se corrige Silver o la dimensión. Un hecho con `sk_cliente` nula rompe los cortes por cliente y esconde el error.

La reconciliación es parte de la carga, no un informe posterior. Si Silver tiene 1 200 líneas del día y el hecho tiene 1 180, faltan 20. El tablero no se da por cerrado.

## Consumo OLAP

El consumidor habitual es una herramienta de BI o un modelo semántico encima de Gold. Esa capa define medidas (`venta`, `margen`), jerarquías (`año > mes > día`) y permisos. No vuelve a limpiar el CSV.

Operaciones OLAP clásicas, dichas en el caso:

| Operación | Qué hace | Ejemplo |
| --- | --- | --- |
| Slice | Fija un valor de una dimensión. | Ventas de marzo. |
| Dice | Fija varios valores. | Marzo, zona Norte, categoría teclados. |
| Drill-down | Baja de un nivel a otro más fino. | De mes a día. |
| Roll-up | Sube a un nivel más agregado. | De ciudad a zona. |
| Pivot | Cambia el eje que va en filas o columnas. | Categorías en columnas, meses en filas. |

Esas operaciones piden dimensiones con jerarquías limpias. Si `dim_fecha` no tiene mes, el drill-down se improvisa en cada reporte.

El warehouse sirve a preguntas repetibles. El lake sirve a preguntas nuevas sobre el detalle. Un científico que necesita el JSON original lee Bronze o Silver. Un director que pregunta el margen del mes lee Gold.

## Calidad y gobierno mínimo

OLAP hereda la calidad de la carga. Cuatro controles bastan para empezar:

| Control | Qué comprueba |
| --- | --- |
| Completitud | El lote del día llegó a Bronze y se promovió. |
| Unicidad | El grano del hecho no se duplica. |
| Integridad | Toda `sk_*` del hecho existe en su dimensión. |
| Cuadre | La suma de `importe` coincide con Silver y, si aplica, con el origen. |

Cada tabla Gold tiene dueño de negocio: quién define qué es un cliente activo, qué es una venta, qué día cierra el corte. Sin esa definición, dos tableros miden cosas distintas con el mismo nombre.

Los datos personales del OLTP no se copian al lake “por si acaso”. Silver y Gold llevan solo lo que el análisis necesita. El detalle identificable, si debe conservarse, queda en una zona con acceso más estrecho.

## Antipatrones frecuentes

| Antipatrón | Por qué duele | Qué hacer |
| --- | --- | --- |
| Reportar contra el OLTP | Frena la operación y mezcla modelos. | Copiar a lake o warehouse y leer ahí. |
| Copiar el ER 3NF al warehouse | El BI reconstruye el negocio con muchos JOIN. | Modelar hechos y dimensiones. |
| Lake sin capas | Nadie sabe qué archivo es el bueno. | Landing, Bronze, Silver y Gold. |
| Gold leído desde el CSV | Cada reporte limpia a su manera. | Gold solo desde Silver. |
| Hecho sin grano declarado | Unas filas son pedidos y otras, líneas. | Una frase: una fila es… |
| Dimensión no conforme | Ventas y devoluciones no cuadran. | Compartir `dim_fecha`, `dim_cliente`, `dim_producto`. |
| SCD 1 en un atributo histórico | Marzo cambia cuando el cliente cambia en abril. | SCD 2 en ese atributo. |
| Carga sin cuadre | El tablero publica un día incompleto. | Reconciliar conteos e importes antes de publicar. |

## Checklist de creación

- [ ] Procesos de negocio y granos declarados.
- [ ] Forma estrella, copo o híbrida elegida y documentada.
- [ ] Dimensiones conformes y política SCD por atributo.
- [ ] Lake con landing, Bronze y Silver, partición y linaje.
- [ ] Gold cargado desde Silver, no desde landing.
- [ ] Rechazos visibles cuando falta una dimensión.
- [ ] Cuadre de conteos e importes antes de publicar el corte.
- [ ] Consumo OLAP sobre Gold, con medidas y jerarquías acordadas.
- [ ] Dueño de negocio para cada medida publicada.

## Glosario

| Término | En este documento |
| --- | --- |
| OLTP | Carga transaccional: registrar pedidos, cobros y stock. |
| OLAP | Carga analítica: agregar y cortar historia por dimensiones. |
| ROLAP | OLAP calculado sobre tablas relacionales. |
| MOLAP | OLAP sobre cubos preagregados. |
| HOLAP | Combinación de ROLAP y MOLAP. |
| Data warehouse | Almacén integrado e histórico, modelado para análisis. |
| Data lake | Repositorio de detalle original o poco transformado. |
| Lakehouse | Lake con tablas y modelo de consumo encima de archivos abiertos. |
| Data mart | Recorte del warehouse para un área, con dimensiones compartidas. |
| Landing | Zona donde aterriza el archivo o el CDC, antes del lake gobernado. |
| Bronze | Capa cruda e inmutable, con linaje de lote. |
| Silver | Capa limpia y conforme, reutilizable. |
| Gold | Capa de consumo: hechos, dimensiones y agregados. |
| Hecho | Tabla del evento medible. Aquí, la línea de venta. |
| Dimensión | Eje descriptivo del análisis: fecha, cliente, producto, ciudad. |
| Grano | Qué representa una fila del hecho. |
| Estrella | Hecho en el centro y dimensiones en un solo nivel, con la jerarquía dentro de cada tabla. |
| Copo de nieve | Hecho en el centro y jerarquías partidas en tablas normalizadas. |
| Estrella híbrida | Unas dimensiones anchas y otras en copo, sobre el mismo hecho. |
| Clave sustituta | Identificador propio del warehouse, `sk_*`. |
| Dimensión conforme | Dimensión compartida por varios hechos o marts. |
| SCD | Tratamiento de un atributo que cambia con el tiempo. |
| ETL | Extraer, transformar y cargar. |
| ELT | Extraer, cargar y transformar en el destino. |
| CDC | Captura de cambios del sistema origen. |
| Medida aditiva | Número que se puede sumar por cualquier dimensión. |
| Drill-down | Bajar de un agregado a un detalle, de mes a día. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. El PDF se imprime desde el HTML que produce Pandoc. El script también regenera los SVG de PlantUML.

```bash
bash scripts/build-olap-warehouse-lake-pdf.sh
```

Hacen falta Java, Graphviz (`dot`), Pandoc, Google Chrome y `puppeteer-core`. El PDF queda en `docs/olap-warehouse-lake.pdf`.

:::
