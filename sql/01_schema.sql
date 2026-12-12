-- Restaurant Ordering System
-- B103 Databases & Big Data - Gisma
-- MariaDB 13.1
--
-- Run this file first. It drops everything and rebuilds the schema,
-- so it can be re-run at any time.

DROP DATABASE IF EXISTS ammar_foodgisma;
CREATE DATABASE ammar_foodgisma;
USE ammar_foodgisma;


-- ------------------------------------------------------------
-- categories
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    name          VARCHAR(50) NOT NULL UNIQUE
);


-- ------------------------------------------------------------
-- products
-- is_available: a product that already appears in orders is never
-- deleted, it is hidden instead (keeps sales history correct)
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id    INT PRIMARY KEY AUTO_INCREMENT,
    category_id   INT NOT NULL,
    name          VARCHAR(100) NOT NULL,
    price         DECIMAL(8,2) NOT NULL CHECK (price > 0),
    is_available  BOOLEAN NOT NULL DEFAULT TRUE,

    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);


-- ------------------------------------------------------------
-- customers
-- every customer is registered, even for takeaway
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20) NOT NULL UNIQUE,
    email         VARCHAR(120) UNIQUE,
    created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- ------------------------------------------------------------
-- employees
-- ------------------------------------------------------------
CREATE TABLE employees (
    employee_id   INT PRIMARY KEY AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    role          VARCHAR(20) NOT NULL CHECK (role IN ('cashier', 'chef', 'manager')),
    hire_date     DATE NOT NULL
);


-- ------------------------------------------------------------
-- orders
-- one cashier takes the order and the payment together,
-- one payment method per order (no split payments)
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id       INT NOT NULL,
    employee_id       INT NOT NULL,
    order_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_type        VARCHAR(20) NOT NULL
                      CHECK (order_type IN ('dine_in', 'takeaway', 'delivery')),
    table_number      INT CHECK (table_number > 0),
    delivery_address  VARCHAR(255),
    delivery_phone    VARCHAR(20),
    status            VARCHAR(20) NOT NULL DEFAULT 'pending'
                      CHECK (status IN ('pending', 'accepted', 'preparing', 'completed', 'cancelled')),
    payment_method    VARCHAR(10) NOT NULL CHECK (payment_method IN ('cash', 'card')),

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),

    -- dine-in needs a table, delivery needs address + phone,
    -- takeaway needs neither
    CHECK (
        (order_type = 'dine_in'  AND table_number IS NOT NULL AND delivery_address IS NULL)
     OR (order_type = 'takeaway' AND table_number IS NULL     AND delivery_address IS NULL)
     OR (order_type = 'delivery' AND table_number IS NULL     AND delivery_address IS NOT NULL
                                 AND delivery_phone IS NOT NULL)
    )
);


-- ------------------------------------------------------------
-- order_items  (junction table, breaks the M:N between orders and products)
-- unit_price is copied at order time, so old reports stay correct
-- after a price change
-- ------------------------------------------------------------
CREATE TABLE order_items (
    order_id     INT NOT NULL,
    product_id   INT NOT NULL,
    quantity     INT NOT NULL CHECK (quantity > 0),
    unit_price   DECIMAL(8,2) NOT NULL CHECK (unit_price > 0),

    PRIMARY KEY (order_id, product_id),

    FOREIGN KEY (order_id)   REFERENCES orders(order_id)     ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
);


-- ------------------------------------------------------------
-- indexes
-- InnoDB already indexes every PK, UNIQUE and FK column.
-- The extra index below is for the sales reports, which always
-- filter on status and group by order_date.
-- ------------------------------------------------------------
CREATE INDEX idx_orders_status_date ON orders (status, order_date);
