-- ============================================================
-- TiendaModa — Schema relacional (PostgreSQL 14+)
-- Autor: Daniel Corrales
-- ============================================================

DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- ------------------------------------------------------------
-- CUSTOMERS
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id    SERIAL PRIMARY KEY,
    email          VARCHAR(150) NOT NULL,
    full_name      VARCHAR(150) NOT NULL,
    city           VARCHAR(80),
    country        VARCHAR(2)  CHECK (country IN ('ES', 'IT')),
    signup_date    DATE        NOT NULL,
    segment        VARCHAR(20) CHECK (segment IN ('B2C', 'B2B'))
);

-- Index para búsquedas frecuentes
CREATE INDEX idx_customers_signup ON customers(signup_date);
CREATE INDEX idx_customers_country ON customers(country);

-- ------------------------------------------------------------
-- PRODUCTS
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    category       VARCHAR(50)  NOT NULL,
    brand          VARCHAR(80),
    cost           NUMERIC(8,2) NOT NULL CHECK (cost >= 0),
    price          NUMERIC(8,2) NOT NULL CHECK (price >= 0)
);

CREATE INDEX idx_products_category ON products(category);

-- ------------------------------------------------------------
-- ORDERS
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id       SERIAL PRIMARY KEY,
    customer_id    INT NOT NULL REFERENCES customers(customer_id),
    order_date     DATE NOT NULL,
    status         VARCHAR(20) CHECK (status IN ('completed', 'cancelled', 'refunded')),
    total_amount   NUMERIC(10,2) NOT NULL
);

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);

-- ------------------------------------------------------------
-- ORDER_ITEMS (líneas de cada orden)
-- ------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id  SERIAL PRIMARY KEY,
    order_id       INT NOT NULL REFERENCES orders(order_id),
    product_id     INT NOT NULL REFERENCES products(product_id),
    quantity       INT NOT NULL CHECK (quantity > 0),
    unit_price     NUMERIC(8,2) NOT NULL,
    discount       NUMERIC(4,2) DEFAULT 0  -- porcentaje 0.00 - 1.00
);

CREATE INDEX idx_items_order ON order_items(order_id);
CREATE INDEX idx_items_product ON order_items(product_id);
