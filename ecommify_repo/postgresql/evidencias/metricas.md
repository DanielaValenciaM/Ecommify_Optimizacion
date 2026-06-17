# Evidencias de Mejoras - PostgreSQL

Métricas medidas con `EXPLAIN (ANALYZE, BUFFERS)` sobre el dataset Olist
(99,441 órdenes, 112,650 items de orden) en Supabase.

## Optimización de consultas

| Técnica | Antes (ms) | Después (ms) | Mejora |
|---|---|---|---|
| Eliminación de función DATE() en WHERE | 39.65 | 11.64 | 70.6% |
| Subconsulta correlacionada → JOIN | 41.40 | 8.91 | 78.5% |
| Subconsultas repetidas → CTE | 1344.92 | 114.72 | 91.5% |

## Índices especializados

| Índice | Tipo | Antes (ms) | Después (ms) | Tamaño | Cambio de plan |
|---|---|---|---|---|---|
| idx_orders_status_date | B-tree compuesto | 15.39 | 22.68 | 3944 kB | Seq → Index Scan |
| idx_orders_delivered_partial | Parcial | 22.51 | 16.13 | 2128 kB | Seq → Index Scan |
| idx_products_specs_gin | GIN (JSONB) | 15.08 | 7.02 | 280 kB | Seq → Index Scan |

Nota: el índice B-tree compuesto aumentó el tiempo absoluto en esta corrida
(15.39 → 22.68 ms) porque con este volumen y datos en caché el costo de recorrer
el índice no supera al Seq Scan. El cambio a Index Scan escala favorablemente
cuando el volumen crece y los datos no caben en memoria.

## Particionamiento

Distribución real de las particiones (RANGE semestral sobre order_purchase_timestamp):

| Partición | Registros |
|---|---|
| orders_p_2016_h2 | 329 |
| orders_p_2017_h1 | 14,611 |
| orders_p_2017_h2 | 30,490 |
| orders_p_2018_h1 | 41,187 |
| orders_p_2018_h2 | 12,824 |
| orders_p_default | 0 |

Comparación de rendimiento con partition pruning:

| Escenario | Tiempo (ms) | Bloques leídos |
|---|---|---|
| Sin particionamiento | 120.69 | 132 |
| Con particionamiento | 29.12 | 0 |

Mejora: 75.9%. El partition pruning hace que PostgreSQL solo escanee la
partición 2018_h1 e ignore las demás.
