-- constraint tests
-- all of these should give an error. run them one by one (ctrl+enter)

USE ammar_foodgisma;


-- 1. delivery without address (CHECK)
INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (1, 1, 'delivery', 'cash');


-- 2. dine in without table number (CHECK)
INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (1, 1, 'dine_in', 'card');


-- 3. negative price (CHECK)
INSERT INTO products (category_id, name, price)
VALUES (1, 'Broken Burger', -5.00);


-- 4. customer 999 does not exist (FOREIGN KEY)
INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (999, 1, 'takeaway', 'cash');


-- 5. delete a product that was sold (RESTRICT)
DELETE FROM products WHERE product_id = 1;


-- 6. same phone number twice (UNIQUE)
INSERT INTO customers (full_name, phone)
VALUES ('Copy Of Omar', '+20 100 111 2233');


-- 7. same product twice in one order (PRIMARY KEY)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 1, 1, 6.00);
