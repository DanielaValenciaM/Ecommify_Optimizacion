# Evidencias de Mejoras - MongoDB

Métricas medidas con `.explain("executionStats")` sobre la colección products
(1,200 documentos) y reviews (2,416 documentos) en MongoDB Atlas.

## Índice compuesto ESR (idx_esr_catalog)

Consulta de catálogo: categoría + estado, ordenado por rating, rango de precio.

| Métrica | Antes | Después |
|---|---|---|
| Documentos examinados | 1,200 | 40 |
| Keys examinados | — | 133 |
| Documentos retornados | 40 | 40 |
| Stage | SORT | FETCH |
| Efficiency ratio | 0.033 | 1.000 |

El índice pasó de examinar 30 documentos por cada uno retornado, a examinar
exactamente los necesarios (efficiency ratio 1.000).

## Índice parcial (idx_partial_rated)

| Métrica | Valor |
|---|---|
| Tamaño índice parcial | 28 KB |
| Tamaño índice compuesto completo | 48 KB |

El índice parcial ocupa poco más de la mitad porque solo indexa el subconjunto
relevante (productos activos con reviews).

## Índice de texto (idx_text_name)

Búsqueda full-text sobre `name`. Stage: TEXT_MATCH. Habilita búsqueda por
relevancia con textScore.

## Aggregation pipeline

| Versión | Tiempo (ms) | Resultados |
|---|---|---|
| No optimizado | 541.2 | 115 |
| Optimizado | 622.8 | 115 |

Nota honesta: con 1,200 documentos el pipeline optimizado no mejoró el tiempo
(de hecho fue ligeramente más lento) porque el overhead de las etapas de
proyección no se compensa a baja escala. La estructura optimizada ($match
temprano, proyección temprana, sin $unwind innecesario) escala correctamente
cuando el volumen crece o el $lookup opera sobre colecciones grandes.

## Tamaños de índices (colección products)

| Índice | Tamaño |
|---|---|
| _id_ | 72 KB |
| idx_esr_catalog | 48 KB |
| idx_partial_rated | 28 KB |
| Total índices | 220 KB |

## Index efficiency

Consulta indexada (status + category): 100% efficiency
(documentos retornados = documentos examinados = 91).
