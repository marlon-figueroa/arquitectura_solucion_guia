---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Azure · datos</p>
<p class="portada-titulo">Migración de datos<br>con arquitectura<br>medallón</p>
<p class="portada-caso">ADF · Storage Account · Elastic Pool</p>
<div class="portada-capas">
<p><span>Origen</span>Landing en blob</p>
<p><span>Lake</span>Bronze y Silver</p>
<p><span>Consumo</span>Gold en SQL</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Los archivos llegan a un Storage Account de entrada. Azure Data Factory los promueve por capas medallón en ADLS Gen2 y deja el modelo de negocio en bases de un elastic pool de Azure SQL Database.</p>
<ul class="portada-lista">
<li>Landing frente a Bronze: convenciones e idempotencia</li>
<li>Pipelines ADF, control por archivo y reconciliación</li>
<li>Gold en pool: staging, MERGE y gobierno de recursos</li>
<li>Programa de migración por fases y antipatrones</li>
</ul>
<p class="portada-nota">Ejemplo didáctico. Los nombres de cuenta, base y pipeline son ficticios.</p>
</div>
</section>

# Guía de migración medallón con ADF y Elastic Pool (SQL)

Esta guía describe cómo migrar cargas por archivo hacia un modelo medallón en Azure cuando el **origen es un Storage Account** (contenedor de landing), el **orquestador es Azure Data Factory (ADF)** y el **destino de consumo es un elastic pool de Azure SQL Database**.

No sustituye un assessment de volumen, licenciamiento ni el diseño de seguridad de tu suscripción. Los conceptos de ADF, elastic pool y ADLS Gen2 se alinean con la documentación de Microsoft; aquí se atajan decisiones de arquitectura y un orden de trabajo.

## Cómo usar esta guía

Conviene leer en este orden:

1. Las tres capas medallón y qué problema resuelve cada una.
2. El origen en Storage Account y por qué **landing no es Bronze**.
3. La arquitectura híbrida recomendada (lake + SQL Gold).
4. Patrones concretos de ADF y tablas de control.
5. El modelo en elastic pool y el programa de migración por fases.
6. La variante SQL-native, solo si tu contexto lo exige.
7. El checklist y los antipatrones antes de pasar a producción.

## Alcance del ejemplo

El caso supone varios datasets que socios o jobs legacy depositan como CSV, Parquet o JSON en un contenedor `landing`. Un segundo Storage Account (o contenedores separados en la misma cuenta ADLS Gen2) aloja `bronze` y `silver`. Las bases `sqldb_gold_*` y `sqldb_etl_control` comparten un elastic pool. Power BI u otras herramientas leen Gold en SQL.

No hay datos reales, credenciales ni JSON de pipeline completos en el texto: solo fragmentos ilustrativos.

## Qué es la arquitectura medallón

La arquitectura medallón organiza los datos en tres capas de **madurez**, no en tres copias arbitrarias del mismo archivo.

| Capa | Pregunta que responde | Contenido típico |
| --- | --- | --- |
| **Bronze** | ¿Qué llegó y cuándo, con trazabilidad? | Datos crudos o semicrudos, inmutables por lote, con columnas de linaje |
| **Silver** | ¿Qué reglas de negocio y calidad aplican? | Tipos corregidos, duplicados resueltos, claves naturales, catálogos alineados |
| **Gold** | ¿Qué consume el negocio o BI? | Hechos y dimensiones, vistas semánticas, agregados listos para consulta |

**Bronze** prioriza **reproceso y auditoría**: si Silver o Gold se equivocan, se reconstruyen desde Bronze sin pedir otro archivo al origen (si el lote sigue en lake o en `processed`).

**Silver** es donde vive la **lógica compartida** entre consumidores. Dos reportes no deberían cada uno limpiar el CSV a su manera.

**Gold** es la **vista de producto**: estable para usuarios SQL, con índices y contratos de datos acordados con el negocio.

En esta guía, Bronze y Silver residen en **ADLS Gen2** (Parquet particionado). Gold reside en **Azure SQL Database dentro de un elastic pool**, porque el consumo esperado es T-SQL, reportes y conexiones existentes.

## Origen en Storage Account

### Landing frente a Bronze

El **Storage Account de origen** cumple el papel de **zona de aterrizaje**: sistemas externos o exportaciones batch escriben en un contenedor, por ejemplo `landing`, sin conocer las reglas del lake medallón.

**Bronze** es la primera capa **gobernada** del programa de datos: particiones analíticas, `batch_id`, columnas `_source_path`, `_source_etag`, `_loaded_at_utc` y política de retención del lake. Un socio no debe escribir directamente en `bronze/`; ADF (o un proceso equivalente) **promueve** landing → Bronze.

Si se mezclan ambos roles en la misma carpeta, se pierde idempotencia, linaje y la posibilidad de reprocesar sin tocar el archivo que el socio aún considera “el suyo”.

### Convención de rutas

Una convención explícita evita escaneos costosos y errores de prefijo:

```text
landing/{sistema_origen}/{dataset}/{yyyy}/{MM}/{dd}/{nombre_archivo}
```

Variantes válidas:

- Sufijo de lote en el nombre: `ventas_20251215_001.csv`.
- Subcarpeta `incoming/` frente a `processed/` y `quarantine/` en el mismo contenedor o en contenedores dedicados.

Documenta si el nombre de archivo es **único por día** o si puede repetirse con **contenido distinto** (mismo nombre, distinto `etag`).

### Contenedores processed y quarantine

Tras una ingestión exitosa a Bronze:

1. **Mover** el blob a `processed/` (Copy + Delete en ADF) o marcarlo como procesado en la tabla de control, según la política de retención.
2. Si falla validación de esquema, filas mínimas o checksum: mover a **`quarantine/`** y disparar alerta (correo, Logic App, Teams).

No borres archivos en landing sin haber verificado la copia en Bronze (conteo de filas, tamaño o hash de contenido).

### Idempotencia por archivo

La tabla `etl.file_ingest` en `sqldb_etl_control` registra cada archivo candidato:

| Columna | Uso |
| --- | --- |
| `container`, `path` | Identidad del blob en origen |
| `etag` o `content_md5` | Detectar reenvío del mismo contenido |
| `status` | `pending`, `bronze_ok`, `failed`, `quarantine` |
| `bronze_path` | Ruta Parquet o raw en ADLS |
| `batch_id`, `rows_ingested` | Reconciliación y auditoría |

Reglas:

- Mismo `path` y mismo `etag` → **no reprocesar** (salvo reproceso manual con flag).
- Mismo `path` y distinto `etag` → **nuevo lote** (el socio sobrescribió o reenvió).

### Disparadores ADF

| Enfoque | Cuándo conviene |
| --- | --- |
| **Event trigger** (Blob created) | Archivos esporádicos; baja latencia tras el drop |
| **Schedule + Get Metadata** / lookup en `file_ingest` | Lotes diarios, prefijo por fecha, control explícito |
| **Tumbling window** | Ventanas fijas y reproceso de franjas fallidas |

Acota siempre el **prefijo** (carpeta del día o del dataset). Evita listar todo el contenedor en cada ejecución.

### Una cuenta o dos cuentas de almacenamiento

| Modelo | Ventaja | Riesgo |
| --- | --- | --- |
| **Dos cuentas** (`stg-origen` + `stg-lake`) | RBAC, firewall y ciclo de vida separados; socios solo escriben en origen | Más enlaces y permisos que administrar |
| **Una cuenta ADLS Gen2** con `landing`, `bronze`, `silver` | Menos recursos; copy interno rápido | Riesgo de que un permiso amplio escriba en `bronze` |

En ambos casos: escritura externa **solo** en landing (o contenedor equivalente).

## Por qué ADF y elastic pool

| Componente | Rol en este diseño |
| --- | --- |
| **Storage Account origen** | Recibe archivos; no ejecuta reglas de negocio |
| **ADF** | Orquesta landing → Bronze → Silver → Gold; dispara validaciones; escribe metadatos de ejecución |
| **ADLS Gen2 (medallón)** | Almacena volumen e historial en Bronze/Silver con costo bajo |
| **Elastic pool** | Comparte capacidad de cómputo entre varias bases Gold y `sqldb_etl_control`; optimizado para **consulta**, no para tablas crudas enormes |
| **Power BI / clientes SQL** | Consumen Gold; no leen landing |

ADF no reemplaza un motor de transformación pesado cuando el volumen crece mucho: **Mapping Data Flows** escalan con el IR de Azure, pero en picos extremos puede valorarse Synapse, Databricks o Fabric. Para la mayoría de migraciones por archivo desde blob, ADF + Data Flows + Copy alcanza.

**Elastic pool** permite varias bases (`sqldb_gold_ventas`, `sqldb_gold_clientes`) sin comprar capacidad fija por base. Dimensiona por **picos concurrentes** (cargas MERGE + usuarios BI), no por el tamaño total del historial en ADLS.

## Arquitectura recomendada (híbrida)

<figure class="apaisada">
<img src="../diagramas/export/medallon-adf-sql.svg" alt="Flujo medallón: Storage Account, ADF, ADLS Bronze y Silver, elastic pool Gold">
<figcaption>Figura 1. Landing en Storage Account, orquestación en ADF, capas Bronze y Silver en ADLS Gen2, Gold y control ETL en elastic pool. Fuente editable: <code>diagramas/export/medallon-adf-sql.svg</code>.</figcaption>
</figure>

### Destino por capa

| Capa | Destino | Formato sugerido |
| --- | --- | --- |
| Landing | Storage Account origen | CSV, Parquet, JSON, ZIP según socio |
| Bronze | ADLS `bronze` | Parquet particionado; opcional copia binaria 1:1 en `bronze/raw` |
| Silver | ADLS `silver` | Parquet conformado |
| Gold | Bases en elastic pool | Tablas relacionales, vistas, índices para BI |

**Por qué no Bronze/Silver solo en SQL:** el pool comparte CPU e IOPS. Tablas crudas gigantes, full refresh diarios e índices redundantes **compiten** con las consultas Gold y encarecen la capacidad. ADLS absorbe historial; el pool queda para datos **curados y dimensionados**.

## Patrones ADF

### Estructura de pipelines

Por **dataset** (no un solo pipeline monolítico):

| Pipeline hijo | Entrada → salida |
| --- | --- |
| `pl_landing_to_bronze` | Blob landing → ADLS bronze (+ filas en `file_ingest`) |
| `pl_bronze_to_silver` | ADLS bronze → ADLS silver (Data Flow) |
| `pl_silver_to_gold` | ADLS silver → staging SQL → MERGE en Gold |

El pipeline padre (`pl_ventas_diario`) encadena hijos, pasa `batch_id`, `prefix_date` y rutas, y registra `etl.batch_run` (inicio, fin, estado, filas).

### Landing → Bronze (Copy activity)

- **Origen:** dataset Binary o DelimitedText según formato; wildcards acotados al prefijo del día.
- **Destino:** dataset Parquet en ADLS con partición `source_system`, `dataset`, `ingest_date`, `batch_id`.
- **Columnas derivadas** (en Data Flow posterior o en plantilla): `_source_storage_account`, `_source_container`, `_source_path`, `_source_etag`, `_adf_run_id`, `_loaded_at_utc`.
- Si el contrato exige conservar el archivo exacto: Copy binario a `bronze/raw/...` y conversión a Parquet en el paso Silver o en un segundo Copy.

Tras éxito: actividad **Delete** o **Move** a `processed/`, o actualización de `status` en `file_ingest`.

### Bronze → Silver (Mapping Data Flow)

Reglas típicas:

- Cast de tipos y formatos de fecha.
- Trim de cadenas; valores nulos acordados.
- **Dedup** por clave natural + orden por `_loaded_at_utc` o número de fila.
- Join a catálogos (lookup datasets o archivos de referencia en Silver).
- Enmascaramiento de PII antes de Gold si aplica.

Escribe en `silver/{dataset}/...` en Parquet, con particiones que faciliten el incremental hacia Gold.

### Silver → Gold

Patrón habitual en elastic pool:

1. ADF Copy o Data Flow exporta el slice del día a una **tabla staging** `stg.{tabla}` (heap o con índice mínimo).
2. Stored Procedure ejecuta `MERGE` hacia `dbo.{tabla}` o hacia hechos/dimensiones.
3. Trunca o particiona staging para la siguiente corrida.

Alternativa: Polybase / external table / `COPY INTO` si la versión y la política de red lo permiten; Copy vía blob de staging sigue siendo el camino más portable en ADF puro.

### Manejo de errores

| Situación | Acción |
| --- | --- |
| Esquema inesperado | Quarantine + `file_ingest.status = quarantine` |
| Fallo transitorio de red | Reintento con backoff en Copy |
| Fallo en MERGE | Rollback de transacción en SP; `batch_run` en failed; Silver intacto para reproceso |
| Archivo vacío | Regla de negocio: fallar o registrar cero filas con alerta informativa |

## Modelado en elastic pool

### Bases frente a esquemas

| Opción | Cuándo |
| --- | --- |
| Varias bases Gold en el pool | Equipos distintos, límites de `MAX` vCore/eDTU por base, blast radius menor |
| Una base con esquemas `gold_finanzas`, `gold_ventas` | Equipo pequeño, gobierno centralizado |

Reserva **`sqldb_etl_control`** liviana: tablas `etl.file_ingest`, `etl.batch_run`, `etl.watermark` (si aplica por dataset continuo).

### Staging y MERGE

La staging absorbe el bulk insert rápido. El `MERGE` aplica upsert idempotente por clave de negocio alineada con Silver. Evita truncar hechos en producción sin ventana acordada: preferir incremental por `ingest_date` o por clave de negocio.

### Índices y estadísticas

- **Gold:** índices alineados a filtros de reportes; actualización de estadísticas tras cargas grandes.
- **No** replicar en SQL tablas Bronze completas salvo depuración puntual con TTL.

### Resource governance

En el pool, define **límites por base** para que un `MERGE` masivo no consuma toda la capacidad compartida. Agenda ventanas de carga Gold fuera del pico de BI cuando sea posible.

## Programa de migración

### Fase 0 — Descubrimiento

Inventario de contenedores y prefijos, formatos, compresión, frecuencia de drop, SLAs y retención en landing. Mapeo **dataset → entidad Gold** y lista de reportes que deben cuadrar en el corte.

### Fase 1 — Landing a Bronze

Implementar pipelines, `file_ingest` y movimiento a `processed`. Validar **conteo de filas**, checksum o muestreo contra el archivo fuente. Convivir con cargas legacy (SSIS, scripts) hasta el corte.

### Fase 2 — Silver y reconciliación

Aplicar reglas de negocio en Data Flows. Cuadros de reconciliación con el DWH o reportes actuales (totales, claves, rangos de fecha). Documentar diferencias aceptadas.

### Fase 3 — Gold y corte de consumidores

Cargar modelo estrella o vistas en el pool. Redirigir Power BI y aplicaciones. Opcional: vistas con nombres compatibles con el legado durante una ventana.

### Rollback y replay

Reprocesar desde Bronze (o desde copia en `processed`) regenerando Silver y Gold sin nuevo drop del socio. `batch_id` nuevo en replay para distinguir corridas en auditoría.

## Seguridad, costos y observabilidad

**Seguridad**

- ADF con **Managed virtual network** y **private endpoints** hacia Storage Account origen, ADLS lake y Azure SQL del pool.
- **Managed identity** de ADF para acceso a storage y Key Vault; evitar secretos en JSON de pipeline en producción.
- RBAC en storage: socios con escritura solo en `landing`; ADF con lectura en origen y lectura/escritura en medallón.
- SQL con autenticación **Entra ID** donde sea viable para operadores; permisos mínimos en staging y `MERGE`.

**Costos**

- Historial largo en **ADLS** (tier adecuado, lifecycle hacia cool/archive si aplica).
- Pool dimensionado por **concurrencia**, no por terabytes crudos.
- ADF: coste por actividad y por minutos de Data Flow; optimizar particiones y no escanear contenedores enteros.

**Observabilidad**

- Monitor de ADF: fallos por pipeline, duración, reintentos.
- `etl.batch_run` y `file_ingest` como fuente para tablero operativo.
- Auditoría SQL y métricas de DTU/eDTU del pool en horarios de carga.

## Variante SQL-native medallón

En proyectos pequeños o con requisito de que **todo** resida en SQL, se pueden definir esquemas `bronze`, `silver` y `gold` en una o varias bases del **mismo elastic pool**, con ADF Copy directo desde landing a tablas `bronze.*`, transformaciones en SQL o Data Flow hacia `silver.*` y vistas o tablas `gold.*`.

| | Híbrido (recomendado) | SQL-native |
| --- | --- | --- |
| Replay de archivos históricos | Fuerte en ADLS | Limitado por tamaño y coste del pool |
| Coste de almacenamiento crudo | Bajo en ADLS | Alto en SQL |
| Operación del lake | Requiere prácticas ADLS | Más simple si el equipo solo conoce SQL |
| Carga concurrente BI + batch | Mejor si crudo fuera del pool | Riesgo de contención en el pool |
| Cuándo conviene | Mayoría de migraciones por archivo | Pocos GB, pocas tablas, regulación o skills |

Si eliges SQL-native, mantén igualmente **`file_ingest`** y separación lógica de capas aunque físicamente todo sea T-SQL.

## Checklist operativo

- [ ] Convención de rutas en landing documentada y comunicada a socios.
- [ ] `file_ingest` con `etag` y estados; prueba de idempotencia.
- [ ] Bronze en Parquet con columnas de linaje.
- [ ] Pipelines modulares (landing → bronze → silver → gold).
- [ ] Quarantine y alertas probadas con archivo corrupto de prueba.
- [ ] Staging + `MERGE` en Gold; no truncados destructivos sin ventana.
- [ ] Límites de recursos por base en el elastic pool.
- [ ] Private endpoints y MI configurados sin secretos en Git.
- [ ] Cuadro de reconciliación firmado antes del corte.
- [ ] Procedimiento de replay documentado.

## Antipatrones

| Antipatrón | Por qué duele |
| --- | --- |
| Escribir directo en `bronze/` desde fuera de ADF | Rompe linaje e idempotencia |
| Listar todo el contenedor sin prefijo de fecha | Coste ADF/storage y ejecuciones largas |
| Full refresh diario de tablas enormes al pool | Agota el elastic pool y compite con BI |
| Duplicar Gold en ADLS y SQL sin dueño claro | Dos verdades; reconciliación imposible |
| Ignorar `etag` y reprocesar siempre | Duplicados en Silver/Gold |
| Borrar landing antes de validar Bronze | Pérdida de evidencia y de replay |
| Índices pesados en copias crudas dentro del pool | Pago de SQL por datos que deberían estar en lake |

## Glosario

| Término | En esta guía |
| --- | --- |
| Landing | Contenedor (o prefijo) donde caen archivos del origen antes del medallón gobernado |
| Bronze | Primera capa en lake: lote inmutable con linaje |
| Silver | Capa conformada en lake |
| Gold | Capa de consumo en elastic pool |
| Elastic pool | Recurso de Azure SQL que comparte capacidad entre varias bases |
| ADF | Azure Data Factory, orquestación y transformación |
| `etag` | Metadato de blob que cambia cuando el contenido cambia |
| `MERGE` | Upsert en T-SQL desde staging hacia tablas destino |