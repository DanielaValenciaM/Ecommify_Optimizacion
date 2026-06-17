# Ecommify — Optimización de Rendimiento (PostgreSQL + MongoDB)

Implementación técnica de la arquitectura híbrida de **Ecommify**, un marketplace
multi-vendedor, con optimización de rendimiento sobre PostgreSQL (módulo
transaccional) y MongoDB (módulo analítico y de catálogo).

Dataset de referencia: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

## Arquitectura

| Sistema | Rol | Plataforma |
|---|---|---|
| PostgreSQL | Módulo transaccional (órdenes, pagos, clientes) | Supabase |
| MongoDB | Módulo analítico y catálogo de productos | MongoDB Atlas |

## Estructura del repositorio

```
.
├── README.md
├── docs/
│   └── Documento_Tecnico_Implementacion_Ecommify.docx
├── postgresql/
│   ├── schema/
│   │   ├── 01_schema.sql          # DDL de las 7 tablas
│   │   ├── 02_indexes.sql         # 3 índices especializados (B-tree, parcial, GIN)
│   │   └── 03_partitioning.sql    # Particionamiento RANGE semestral
│   ├── queries/
│   │   └── optimized_queries.sql  # Consultas optimizadas (antes/después)
│   └── evidencias/
│       └── metricas.md            # Métricas medidas con EXPLAIN ANALYZE
├── mongodb/
│   ├── schema/
│   │   └── indexes.js             # Índices ESR, parcial y de texto
│   ├── queries/
│   │   └── aggregation_pipeline.js # Pipeline optimizado de 6 stages
│   └── evidencias/
│       └── metricas.md            # Métricas medidas con explain()
└── notebooks/
    ├── U3_MongoDB_Esquemas.ipynb       # Diseño de esquemas flexibles
    ├── U3_MongoDB_Sharding.ipynb       # Sharding y replica sets
    ├── U4_PostgreSQL_Investigacion.ipynb   # EXPLAIN/ANALYZE, estrategia de índices
    ├── U4_PostgreSQL_Implementacion.ipynb  # Implementación con métricas
    └── U5_MongoDB_Optimizacion.ipynb       # Optimización MongoDB (ESR, pipeline)
```

## Setup

### PostgreSQL (Supabase)

1. Crear un proyecto en [Supabase](https://supabase.com) (región São Paulo).
2. Obtener el connection string del **Session Pooler** (IPv4, necesario para Colab).
3. Ejecutar los scripts en orden:
   ```sql
   \i postgresql/schema/01_schema.sql
   \i postgresql/schema/02_indexes.sql
   \i postgresql/schema/03_partitioning.sql
   ```
4. Cargar los datos del dataset Olist (ver notebook `U4_PostgreSQL_Investigacion.ipynb`).

### MongoDB (Atlas)

1. Crear un cluster M0 en [MongoDB Atlas](https://www.mongodb.com/cloud/atlas) (región sa-east-1).
2. Configurar Network Access con `0.0.0.0/0` (acceso desde Colab).
3. Obtener el connection string (driver Python).
4. Ejecutar el notebook `U5_MongoDB_Optimizacion.ipynb`, que crea índices y datos.
5. Los índices también pueden crearse manualmente con `mongodb/schema/indexes.js`.

### Notebooks (Google Colab)

1. Subir el notebook a [Google Colab](https://colab.research.google.com).
2. Para los notebooks de PostgreSQL: subir el `archive.zip` de Kaggle al panel de archivos.
3. Reemplazar el connection string con el propio.
4. Ejecutar celda por celda.

## Resultados destacados

### PostgreSQL

| Optimización | Mejora |
|---|---|
| Subconsultas repetidas → CTE | 91.5% (1344.92 → 114.72 ms) |
| Subconsulta correlacionada → JOIN | 78.5% (41.40 → 8.91 ms) |
| Particionamiento (partition pruning) | 75.9% (120.69 → 29.12 ms) |
| Eliminación de función en WHERE | 70.6% (39.65 → 11.64 ms) |
| Índice GIN sobre JSONB | 53.4% (15.08 → 7.02 ms) |

### MongoDB

| Optimización | Resultado |
|---|---|
| Índice compuesto ESR | Docs examinados 1,200 → 40 (efficiency 0.033 → 1.000) |
| Índice parcial | 28 KB (vs 48 KB del completo) |
| Index efficiency | 100% (retornados = examinados) |

## Limitaciones del free tier

- **MongoDB Atlas M0**: Performance Advisor con funcionalidad reducida; suplido
  con análisis manual vía `.explain("executionStats")`. Sin sharding real
  (diseño teórico con simulación de distribución).
- **Supabase free**: conexión directa usa IPv6 (no soportada por Colab); se usa
  el Session Pooler (IPv4). Sharding no disponible.

## Tecnologías

PostgreSQL · MongoDB · Supabase · MongoDB Atlas · Python · pymongo · psycopg2 · Google Colab
