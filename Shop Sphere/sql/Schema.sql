CREATE DATABASE IF NOT EXISTS shopsphare;
USE shopsphare;

-- ============================================================
-- ShopSphere E-Commerce Analytics -- Schema (MySql)
-- A practice database for an online electronics / home-goods
-- / sporting-goods retailer.
-- ============================================================
DROP TABLE IF EXISTS product_price_history CASCADE;
DROP TABLE IF EXISTS audit_log CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;


-- ------------------------------------------------------------
-- Employees: self-referencing hierarchy (CEO -> VP -> Manager -> Rep)
-- Used for: recursive CTEs, salary audit triggers
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS employees (
    employee_id INTEGER AUTO_INCREMENT PRIMARY KEY ,
    full_name VARCHAR(100) NOT NULL ,
    email     VARCHAR(150) NOT NULL UNIQUE,
    job_title VARCHAR(80)  NOT NULL,
    department VARCHAR(50)  NOT NULL,
    manager_id INTEGER ,
    hire_date DATE NOT NULL,
    salary NUMERIC(10,2) NOT NULL CHECK (salary > 0),
    CONSTRAINT fk_EmpToManger FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
);


-- ------------------------------------------------------------
-- Categories: self-referencing hierarchy (parent -> sub-category)
-- Used for: recursive CTEs (category tree)
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id         INTEGER AUTO_INCREMENT PRIMARY KEY,
    category_name       VARCHAR(80) NOT NULL,
    parent_category_id  INTEGER REFERENCES categories(category_id)
);

CREATE TABLE products (
    product_id      INTEGER PRIMARY KEY,
    product_name    VARCHAR(120) NOT NULL,
    category_id     INTEGER NOT NULL REFERENCES categories(category_id),
    unit_price      NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    stock_quantity  INTEGER NOT NULL CHECK (stock_quantity >= 0),
    is_active       BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE customers (
    customer_id     INTEGER AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    country         VARCHAR(60) NOT NULL,
    signup_date     DATE NOT NULL,
    loyalty_tier    VARCHAR(10) NOT NULL CHECK (loyalty_tier IN ('Bronze','Silver','Gold'))
);

CREATE TABLE orders (
    order_id          INTEGER AUTO_INCREMENT PRIMARY KEY,
    customer_id       INTEGER NOT NULL REFERENCES customers(customer_id),
    employee_id       INTEGER REFERENCES employees(employee_id),   -- NULL = self-service online order
    order_date        DATE NOT NULL,
    status             VARCHAR(12) NOT NULL
                        CHECK (status IN ('Pending','Shipped','Delivered','Cancelled','Returned')),
    shipping_country  VARCHAR(60) NOT NULL
);

CREATE TABLE order_items (
    order_item_id           SERIAL PRIMARY KEY,
    order_id                 INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id                INTEGER NOT NULL REFERENCES products(product_id),
    quantity                  INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_at_purchase    NUMERIC(10,2) NOT NULL CHECK (unit_price_at_purchase > 0)
);

CREATE TABLE payments (
    payment_id       INTEGER AUTO_INCREMENT PRIMARY KEY,
    order_id         INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    payment_date     DATE NOT NULL,
    amount           NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    payment_method   VARCHAR(15) NOT NULL
                      CHECK (payment_method IN ('CreditCard','PayPal','BankTransfer','GiftCard')),
    payment_status   VARCHAR(10) NOT NULL
                      CHECK (payment_status IN ('Completed','Failed','Refunded'))
);

CREATE TABLE reviews (
    review_id     SERIAL PRIMARY KEY,
    product_id     INTEGER NOT NULL REFERENCES products(product_id),
    customer_id    INTEGER NOT NULL REFERENCES customers(customer_id),
    rating         INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_text    TEXT,
    review_date    DATE NOT NULL
);


-- ------------------------------------------------------------
-- Support tables for Section 5 (triggers / audit logging).
-- Left empty here -- your triggers will populate them.
-- ------------------------------------------------------------
CREATE TABLE audit_log (
    log_id        SERIAL PRIMARY KEY,
    table_name    VARCHAR(50) NOT NULL,
    operation     VARCHAR(10) NOT NULL CHECK (operation IN ('INSERT','UPDATE','DELETE')),
    record_id     INTEGER,
    changed_by    VARCHAR(100) DEFAULT (CURRENT_USER()),
    old_data      JSON,
    new_data      JSON,
    changed_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE product_price_history (
    history_id    INTEGER AUTO_INCREMENT PRIMARY KEY,
    product_id     INTEGER NOT NULL REFERENCES products(product_id),
    old_price      NUMERIC(10,2),
    new_price      NUMERIC(10,2),
    changed_at     TIMESTAMP NOT NULL DEFAULT NOW()
);


-- ------------------------------------------------------------
-- Helpful indexes (not required, but realistic)
-- ------------------------------------------------------------
CREATE INDEX idx_orders_customer     ON orders(customer_id);
CREATE INDEX idx_orders_employee     ON orders(employee_id);
CREATE INDEX idx_order_items_order   ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_payments_order      ON payments(order_id);
CREATE INDEX idx_reviews_product     ON reviews(product_id);

