-- =====================================================
-- Ecommify - Consultas criticas optimizadas PostgreSQL
-- Cada bloque muestra version ANTES y DESPUES con su mejora medida
-- =====================================================

-- -----------------------------------------------------
-- TECNICA 1: Sargabilidad (eliminar funcion en WHERE)
-- Mejora medida: 39.65 ms -> 11.64 ms (70.6%)
-- -----------------------------------------------------

-- ANTES: la funcion DATE() impide usar indice
-- SELECT COUNT(*) FROM orders
-- WHERE DATE(order_purchase_timestamp) = '2018-01-15';

-- DESPUES: rango sargable sobre la columna
SELECT COUNT(*) FROM orders
WHERE order_purchase_timestamp >= '2018-01-15 00:00:00'
  AND order_purchase_timestamp <  '2018-01-16 00:00:00';


-- -----------------------------------------------------
-- TECNICA 2: Subconsulta correlacionada -> JOIN
-- Mejora medida: 41.40 ms -> 8.91 ms (78.5%)
-- -----------------------------------------------------

-- ANTES: subconsulta correlacionada (una ejecucion por fila)
-- SELECT o.order_id, o.order_status,
--   (SELECT SUM(oi.price) FROM order_items oi WHERE oi.order_id = o.order_id) AS total
-- FROM orders o WHERE o.order_status = 'delivered' LIMIT 1000;

-- DESPUES: JOIN con agregacion
SELECT o.order_id, o.order_status, SUM(oi.price) AS total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY o.order_id, o.order_status
LIMIT 1000;


-- -----------------------------------------------------
-- TECNICA 3: Subconsultas repetidas -> CTE
-- Mejora medida: 1344.92 ms -> 114.72 ms (91.5%)
-- -----------------------------------------------------

-- DESPUES: CTE calcula la agregacion una sola vez
WITH cat_stats AS (
  SELECT p.category_name, SUM(oi.price) AS revenue, COUNT(*) AS items
  FROM order_items oi
  JOIN products p ON oi.product_id = p.product_id
  WHERE p.category_name IS NOT NULL
  GROUP BY p.category_name
)
SELECT category_name, revenue, items FROM cat_stats LIMIT 20;


-- -----------------------------------------------------
-- Consulta sobre tabla particionada (partition pruning)
-- Mejora medida: 120.69 ms -> 29.12 ms (75.9%), bloques 132 -> 0
-- PostgreSQL solo escanea la particion 2018_h1
-- -----------------------------------------------------
SELECT COUNT(*),
       AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp))/86400)
FROM orders_partitioned
WHERE order_purchase_timestamp >= '2018-01-01'
  AND order_purchase_timestamp <  '2018-07-01'
  AND order_status = 'delivered';


-- -----------------------------------------------------
-- Para medir cualquier consulta, anteponer:
-- EXPLAIN (ANALYZE, BUFFERS) <consulta>;
-- -----------------------------------------------------
