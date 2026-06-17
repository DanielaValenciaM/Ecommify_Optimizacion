-- =====================================================
-- Ecommify - Esquema PostgreSQL (modulo transaccional)
-- Dataset: Brazilian E-Commerce Public Dataset (Olist)
-- Plataforma: Supabase
-- =====================================================

-- Limpieza previa
DROP TABLE IF EXISTS order_reviews CASCADE;
DROP TABLE IF EXISTS order_payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS sellers CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- =====================================================
-- Tabla: customers
-- =====================================================
CREATE TABLE customers (
  customer_id        TEXT PRIMARY KEY,
  customer_unique_id TEXT NOT NULL,
  zip_code_prefix    TEXT,
  city               VARCHAR(100),
  state              CHAR(2)
);

-- =====================================================
-- Tabla: sellers
-- =====================================================
CREATE TABLE sellers (
  seller_id       TEXT PRIMARY KEY,
  zip_code_prefix TEXT,
  city            VARCHAR(100),
  state           CHAR(2)
);

-- =====================================================
-- Tabla: products
-- Usa JSONB para specifications (atributos variables por categoria)
-- =====================================================
CREATE TABLE products (
  product_id     TEXT PRIMARY KEY,
  category_name  VARCHAR(100),
  weight_g       NUMERIC,
  specifications JSONB DEFAULT '{}'
);

-- =====================================================
-- Tabla: orders
-- Tipos temporales TIMESTAMPTZ
-- =====================================================
CREATE TABLE orders (
  order_id                      TEXT PRIMARY KEY,
  customer_id                   TEXT,
  order_status                  VARCHAR(20) NOT NULL,
  order_purchase_timestamp      TIMESTAMPTZ NOT NULL,
  order_approved_at             TIMESTAMPTZ,
  order_delivered_customer_date TIMESTAMPTZ,
  order_estimated_delivery_date TIMESTAMPTZ
);

-- =====================================================
-- Tabla: order_items
-- PK compuesta (order_id, order_item_id)
-- =====================================================
CREATE TABLE order_items (
  order_id            TEXT,
  order_item_id       SMALLINT,
  product_id          TEXT,
  seller_id           TEXT,
  shipping_limit_date TIMESTAMPTZ,
  price               NUMERIC(10,2),
  freight_value       NUMERIC(10,2),
  PRIMARY KEY (order_id, order_item_id)
);

-- =====================================================
-- Tabla: order_payments
-- PK compuesta (order_id, payment_sequential)
-- =====================================================
CREATE TABLE order_payments (
  order_id             TEXT,
  payment_sequential   SMALLINT,
  payment_type         VARCHAR(20),
  payment_installments SMALLINT,
  payment_value        NUMERIC(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);

-- =====================================================
-- Tabla: order_reviews
-- =====================================================
CREATE TABLE order_reviews (
  review_id              TEXT,
  order_id               TEXT,
  review_score           SMALLINT,
  review_comment_title   VARCHAR(200),
  review_comment_message TEXT,
  review_creation_date   TIMESTAMPTZ
);
