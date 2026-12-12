-- Restaurant Ordering System - sample data
-- Run after 01_schema.sql
--
-- A few rows are there on purpose, to test specific cases:
--   * Classic Burger cost 6.00 until end of October, then 6.50
--     (old orders keep the old unit_price)
--   * Fish Burger was sold in September, then hidden (is_available = FALSE)
--   * Ice Cream has never been sold
--   * customer 8 registered but never ordered
--   * orders 6 and 18 are cancelled, 19 and 20 are still open

USE ammar_foodgisma;

-- empty all tables first, so this file can be re-run safely.
-- TRUNCATE also resets AUTO_INCREMENT back to 1.
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE products;
TRUNCATE TABLE categories;
TRUNCATE TABLE customers;
TRUNCATE TABLE employees;
SET FOREIGN_KEY_CHECKS = 1;


INSERT INTO categories (name) VALUES
    ('Burgers'),
    ('Pizza'),
    ('Drinks'),
    ('Desserts');


INSERT INTO products (category_id, name, price, is_available) VALUES
    (1, 'Classic Burger',  6.50, TRUE),
    (1, 'Cheese Burger',   7.20, TRUE),
    (1, 'Chicken Burger',  6.90, TRUE),
    (2, 'Margherita',      8.00, TRUE),
    (2, 'Pepperoni',       9.50, TRUE),
    (2, 'Veggie Pizza',    8.80, TRUE),
    (3, 'Cola',            2.00, TRUE),
    (3, 'Orange Juice',    2.80, TRUE),
    (3, 'Water',           1.20, TRUE),
    (4, 'Chocolate Cake',  4.50, TRUE),
    (4, 'Cheesecake',      4.90, TRUE),
    (4, 'Ice Cream',       3.50, TRUE),
    (1, 'Fish Burger',     7.00, FALSE);


INSERT INTO customers (full_name, phone, email, created_at) VALUES
    ('Omar Khaled',    '+20 100 111 2233', 'omar.khaled@mail.com',  '2026-08-20 10:00:00'),
    ('Sara Mahmoud',   '+20 101 222 3344', 'sara.m@mail.com',       '2026-08-22 15:30:00'),
    ('Youssef Adel',   '+20 102 333 4455', NULL,                    '2026-09-01 11:10:00'),
    ('Nour Hassan',    '+20 106 444 5566', 'nour.hassan@mail.com',  '2026-09-10 18:45:00'),
    ('Karim Fathy',    '+20 109 555 6677', 'karim.f@mail.com',      '2026-09-20 13:00:00'),
    ('Mariam Samir',   '+20 111 666 7788', 'mariam.samir@mail.com', '2026-10-01 20:20:00'),
    ('Ahmed Tarek',    '+20 112 777 8899', NULL,                    '2026-10-15 09:40:00'),
    ('Laila Mostafa',  '+20 114 888 9900', 'laila.m@mail.com',      '2026-11-30 17:00:00');


INSERT INTO employees (full_name, role, hire_date) VALUES
    ('Hany Ibrahim',   'cashier', '2025-03-01'),
    ('Mona Ali',       'cashier', '2025-06-15'),
    ('Tamer Salah',    'cashier', '2026-01-10'),
    ('Rami Nabil',     'chef',    '2024-11-01'),
    ('Dina Fouad',     'manager', '2024-09-01');


INSERT INTO orders
    (customer_id, employee_id, order_date, order_type, table_number,
     delivery_address, delivery_phone, status, payment_method)
VALUES
    -- September
    (1, 1, '2026-09-03 12:15:00', 'dine_in',  4,    NULL, NULL, 'completed', 'cash'),
    (2, 2, '2026-09-03 19:40:00', 'delivery', NULL, '12 Tahrir St, Apt 5, Dokki', '+20 101 222 3344', 'completed', 'card'),
    (3, 1, '2026-09-07 13:05:00', 'takeaway', NULL, NULL, NULL, 'completed', 'cash'),
    (1, 3, '2026-09-12 20:10:00', 'dine_in',  2,    NULL, NULL, 'completed', 'card'),
    (4, 2, '2026-09-18 18:30:00', 'delivery', NULL, '7 Nile Corniche, Floor 3, Maadi', '+20 106 444 5566', 'completed', 'cash'),
    (5, 1, '2026-09-25 14:00:00', 'takeaway', NULL, NULL, NULL, 'cancelled', 'card'),
    -- October
    (2, 3, '2026-10-02 12:45:00', 'dine_in',  7,    NULL, NULL, 'completed', 'card'),
    (6, 2, '2026-10-05 21:00:00', 'delivery', NULL, '30 Abbas El Akkad, Nasr City', '+20 111 666 7788', 'completed', 'card'),
    (3, 1, '2026-10-11 13:20:00', 'dine_in',  1,    NULL, NULL, 'completed', 'cash'),
    (1, 2, '2026-10-15 19:10:00', 'takeaway', NULL, NULL, NULL, 'completed', 'card'),
    (7, 3, '2026-10-20 20:35:00', 'delivery', NULL, '5 Mohandiseen Sq, Apt 12', '+20 112 777 8899', 'completed', 'cash'),
    (4, 1, '2026-10-26 12:00:00', 'dine_in',  3,    NULL, NULL, 'completed', 'card'),
    -- November
    (5, 2, '2026-11-01 18:50:00', 'takeaway', NULL, NULL, NULL, 'completed', 'cash'),
    (2, 3, '2026-11-06 20:15:00', 'delivery', NULL, '12 Tahrir St, Apt 5, Dokki', '+20 101 222 3344', 'completed', 'card'),
    (6, 1, '2026-11-12 13:40:00', 'dine_in',  5,    NULL, NULL, 'completed', 'card'),
    (1, 2, '2026-11-18 19:25:00', 'delivery', NULL, '88 Heliopolis Rd, Villa 2', '+20 100 111 2233', 'completed', 'card'),
    (3, 3, '2026-11-24 12:30:00', 'takeaway', NULL, NULL, NULL, 'completed', 'cash'),
    (7, 1, '2026-11-29 20:05:00', 'dine_in',  6,    NULL, NULL, 'cancelled', 'cash'),
    -- December (still open)
    (4, 2, '2026-12-10 13:10:00', 'takeaway', NULL, NULL, NULL, 'preparing', 'card'),
    (2, 3, '2026-12-10 19:55:00', 'delivery', NULL, '12 Tahrir St, Apt 5, Dokki', '+20 101 222 3344', 'pending', 'card');


-- unit_price = the price on the day of the order
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 2, 6.00),  (1, 7, 2, 2.00),
    (2, 5, 1, 9.50),  (2, 8, 1, 2.80),  (2, 10, 1, 4.50),
    (3, 13, 1, 7.00), (3, 9, 1, 1.20),
    (4, 2, 1, 7.20),  (4, 4, 1, 8.00),  (4, 7, 2, 2.00),
    (5, 5, 2, 9.50),  (5, 7, 3, 2.00),
    (6, 3, 1, 6.90),
    (7, 1, 1, 6.00),  (7, 6, 1, 8.80),  (7, 11, 2, 4.90),
    (8, 4, 2, 8.00),  (8, 8, 2, 2.80),
    (9, 2, 2, 7.20),  (9, 9, 2, 1.20),
    (10, 1, 3, 6.00), (10, 7, 3, 2.00),
    (11, 5, 1, 9.50), (11, 3, 1, 6.90), (11, 10, 1, 4.50),
    (12, 6, 1, 8.80), (12, 7, 1, 2.00),
    (13, 1, 2, 6.50), (13, 8, 1, 2.80),
    (14, 5, 2, 9.50), (14, 11, 1, 4.90), (14, 7, 2, 2.00),
    (15, 2, 1, 7.20), (15, 1, 1, 6.50), (15, 10, 2, 4.50),
    (16, 4, 1, 8.00), (16, 9, 2, 1.20),
    (17, 3, 2, 6.90),
    (18, 6, 1, 8.80),
    (19, 1, 1, 6.50), (19, 7, 1, 2.00),
    (20, 5, 1, 9.50), (20, 2, 1, 7.20);
