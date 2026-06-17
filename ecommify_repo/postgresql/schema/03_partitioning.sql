-- =====================================================
-- Ecommify - Particionamiento declarativo PostgreSQL
-- Tabla: orders | Tipo: RANGE | Columna: order_purchase_timestamp
-- Granularidad: semestral | Incluye particion DEFAULT
-- =====================================================

DROP TABLE IF EXISTS orders_partitioned CASCADE;

-- Tabla particionada por RANGE de fecha
CREATE TABLE orders_partitioned (
  order_id                      TEXT NOT NULL,
  customer_id                   TEXT,
  order_status                  VARCHAR(20) NOT NULL,
  order_purchase_timestamp      TIMESTAMPTZ NOT NULL,
  order_approved_at             TIMESTAMPTZ,
  order_delivered_customer_date TIMESTAMPTZ,
  order_estimated_delivery_date TIMESTAMPTZ,
  PRIMARY KEY (order_id, order_purchase_timestamp)
) PARTITION BY RANGE (order_purchase_timestamp);

-- Particiones semestrales
-- Distribucion real medida (dataset Olist):
--   2016_h2:    329 | 2017_h1: 14,611 | 2017_h2: 30,490
--   2018_h1: 41,187 | 2018_h2: 12,824 | default:      0
CREATE TABLE orders_p_2016_h2 PARTITION OF orders_partitioned
  FOR VALUES FROM ('2016-07-01') TO ('2017-01-01');

CREATE TABLE orders_p_2017_h1 PARTITION OF orders_partitioned
  FOR VALUES FROM ('2017-01-01') TO ('2017-07-01');

CREATE TABLE orders_p_2017_h2 PARTITION OF orders_partitioned
  FOR VALUES FROM ('2017-07-01') TO ('2018-01-01');

CREATE TABLE orders_p_2018_h1 PARTITION OF orders_partitioned
  FOR VALUES FROM ('2018-01-01') TO ('2018-07-01');

CREATE TABLE orders_p_2018_h2 PARTITION OF orders_partitioned
  FOR VALUES FROM ('2018-07-01') TO ('2019-01-01');

-- Particion DEFAULT (catch-all para fechas fuera de rango)
CREATE TABLE orders_p_default PARTITION OF orders_partitioned DEFAULT;

-- Migrar datos desde la tabla original
INSERT INTO orders_partitioned SELECT * FROM orders;

-- Indice heredado por todas las particiones
CREATE INDEX idx_op_status
  ON orders_partitioned(order_status, order_purchase_timestamp);

ANALYZE orders_partitioned;

-- -----------------------------------------------------
-- MANTENIMIENTO:
-- Politica de retencion: 24 meses de datos calientes.
-- Archivado: particiones antiguas se pueden DETACH y exportar
--            a almacenamiento frio sin afectar la tabla principal.
-- Creacion automatica: usar pg_partman o pg_cron para crear la
--            particion del siguiente semestre antes de su fecha.
-- -----------------------------------------------------
