-- =====================================================
-- Ecommify - Indices especializados PostgreSQL
-- Cada indice esta justificado por el patron de consulta que optimiza
-- =====================================================

-- -----------------------------------------------------
-- INDICE 1: B-tree compuesto
-- Tipo: B-tree compuesto
-- Optimiza: filtros simultaneos por estado y rango de fecha
-- Patron: WHERE order_status = X AND order_purchase_timestamp BETWEEN ...
-- Tamano medido: 3944 kB
-- Trade-off: ocupa mas espacio; solo util si filtra por el prefijo (status)
-- -----------------------------------------------------
CREATE INDEX idx_orders_status_date
  ON orders(order_status, order_purchase_timestamp);

-- -----------------------------------------------------
-- INDICE 2: Indice parcial
-- Tipo: B-tree parcial (con clausula WHERE)
-- Optimiza: consultas que siempre filtran por estado 'delivered' (97% de casos)
-- Patron: WHERE order_status = 'delivered' AND ...
-- Tamano medido: 2128 kB (vs 3944 kB del indice completo)
-- Trade-off: solo sirve para el valor 'delivered'
-- -----------------------------------------------------
CREATE INDEX idx_orders_delivered_partial
  ON orders(order_purchase_timestamp)
  WHERE order_status = 'delivered';

-- -----------------------------------------------------
-- INDICE 3: GIN sobre JSONB
-- Tipo: GIN (Generalized Inverted Index)
-- Optimiza: busqueda dentro de campos JSONB de specifications
-- Patron: WHERE specifications @> '{"brand": "Samsung"}'
-- Tamano medido: 280 kB
-- Trade-off: mas grande y lento de actualizar que B-tree,
--            pero unica opcion eficiente para busqueda en JSONB
-- -----------------------------------------------------
CREATE INDEX idx_products_specs_gin
  ON products USING GIN (specifications);

-- Indices de apoyo para JOINs (claves foraneas)
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_order_items_seller  ON order_items(seller_id);
CREATE INDEX idx_orders_customer     ON orders(customer_id);

-- Actualizar estadisticas tras crear indices
ANALYZE;
