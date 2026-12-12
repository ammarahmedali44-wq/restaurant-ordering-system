-- Restaurant Ordering System - constraint tests
-- Every statement below is SUPPOSED TO FAIL.
-- Run them one at a time (Ctrl+Enter) to show the database rejects bad data.

USE ammar_foodgisma;


-- 1. CHECK: a delivery order without an address
INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (1, 1, 'delivery', 'cash');


-- 2. CHECK: a dine-in order without a table number
INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (1, 1, 'dine_in', 'card');


-- 3. CHECK: a product with a negative price
INSERT INTO products (category_id, name, price)
VALUES (1, 'Broken Burger', -5.00);


-- 4. FOREIGN KEY: an order for a customer that does not exist
INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (999, 1, 'takeaway', 'cash');


-- 5. ON DELETE RESTRICT: deleting a product that already has orders
DELETE FROM products WHERE product_id = 1;


-- 6. UNIQUE: a second customer with the same phone number
INSERT INTO customers (full_name, phone)
VALUES ('Copy Of Omar', '+20 100 111 2233');


-- 7. COMPOSITE PRIMARY KEY: the same product twice in one order
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 1, 1, 6.00);
