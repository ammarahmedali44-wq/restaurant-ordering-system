-- queries, run after 01 and 02
-- part A = CRUD, part B = reports
-- sales = completed orders only (cancelled and open orders don't count)

USE ammar_foodgisma;


-- ---------- PART A: CRUD ----------

-- A1. new order with 2 items
-- in a transaction so everything is saved or nothing
START TRANSACTION;

INSERT INTO orders (customer_id, employee_id, order_type, payment_method)
VALUES (3, 1, 'takeaway', 'card');

SET @new_order = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT @new_order, product_id, 2, price FROM products WHERE product_id = 2;

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT @new_order, product_id, 2, price FROM products WHERE product_id = 7;

COMMIT;

SELECT * FROM order_items WHERE order_id = @new_order;


-- A2. menu (only available products)
SELECT c.name AS category,
       p.name AS product,
       p.price
FROM products p
JOIN categories c ON c.category_id = p.category_id
WHERE p.is_available = TRUE
ORDER BY c.name, p.price;


-- A3. change order status
UPDATE orders SET status = 'accepted'  WHERE order_id = @new_order;
UPDATE orders SET status = 'completed' WHERE order_id = @new_order;


-- A4. change a price (old orders keep the old price)
UPDATE products SET price = 2.20 WHERE name = 'Cola';


-- A5. cancel an order, only if it is still pending
UPDATE orders
SET status = 'cancelled'
WHERE order_id = 20
  AND status = 'pending';


-- A6. hide a product instead of deleting it
UPDATE products SET is_available = FALSE WHERE name = 'Veggie Pizza';


-- A7. delete the order from A1, its items are deleted too (CASCADE)
DELETE FROM orders WHERE order_id = @new_order;

SELECT COUNT(*) AS items_left_for_deleted_order
FROM order_items
WHERE order_id = @new_order;


-- ---------- PART B: REPORTS ----------

-- view with the total of each order (used in many reports)
CREATE OR REPLACE VIEW order_totals AS
SELECT o.order_id,
       o.customer_id,
       o.employee_id,
       o.order_date,
       o.order_type,
       o.payment_method,
       o.status,
       SUM(oi.quantity * oi.unit_price) AS total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id;


-- B1. sales per month
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       COUNT(*)                         AS orders,
       SUM(total)                       AS revenue
FROM order_totals
WHERE status = 'completed'
GROUP BY month
ORDER BY month;


-- B2. top 5 products
SELECT p.name,
       SUM(oi.quantity)                 AS units_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'completed'
GROUP BY p.product_id, p.name
ORDER BY units_sold DESC
LIMIT 5;


-- B3. revenue per category
SELECT c.name                           AS category,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders     o ON o.order_id    = oi.order_id
JOIN products   p ON p.product_id  = oi.product_id
JOIN categories c ON c.category_id = p.category_id
WHERE o.status = 'completed'
GROUP BY c.category_id, c.name
ORDER BY revenue DESC;


-- B4. best customers
SELECT cu.full_name,
       COUNT(t.order_id) AS orders,
       SUM(t.total)      AS total_spent
FROM customers cu
JOIN order_totals t ON t.customer_id = cu.customer_id
WHERE t.status = 'completed'
GROUP BY cu.customer_id, cu.full_name
ORDER BY total_spent DESC;


-- B5. average order value per order type
SELECT order_type,
       COUNT(*)            AS orders,
       ROUND(AVG(total),2) AS avg_order_value
FROM order_totals
WHERE status = 'completed'
GROUP BY order_type;


-- B6. products never sold
SELECT p.name, p.price, p.is_available
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.product_id IS NULL;


-- B7. customers who never ordered
SELECT cu.full_name, cu.phone, cu.created_at
FROM customers cu
LEFT JOIN orders o ON o.customer_id = cu.customer_id
WHERE o.order_id IS NULL;


-- B8. cashiers with sales over 50
SELECT e.full_name,
       COUNT(t.order_id) AS orders_handled,
       SUM(t.total)      AS revenue
FROM employees e
JOIN order_totals t ON t.employee_id = e.employee_id
WHERE t.status = 'completed'
GROUP BY e.employee_id, e.full_name
HAVING SUM(t.total) > 50
ORDER BY revenue DESC;


-- B9. orders above the average
SELECT order_id, order_date, order_type, total
FROM order_totals
WHERE status = 'completed'
  AND total > (SELECT AVG(total) FROM order_totals WHERE status = 'completed')
ORDER BY total DESC;


-- B10. classic burger: price paid vs price today
SELECT o.order_id,
       DATE(o.order_date) AS order_day,
       oi.unit_price      AS price_paid,
       p.price            AS price_today
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE p.name = 'Classic Burger'
ORDER BY o.order_date;


-- B11. cancelled orders
SELECT COUNT(*)   AS cancelled_orders,
       SUM(total) AS value_not_sold
FROM order_totals
WHERE status = 'cancelled';


-- B12. receipt for order 14
SELECT o.order_id,
       o.order_date,
       cu.full_name   AS customer,
       e.full_name    AS cashier,
       o.order_type,
       p.name         AS item,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM orders o
JOIN customers   cu ON cu.customer_id = o.customer_id
JOIN employees   e  ON e.employee_id  = o.employee_id
JOIN order_items oi ON oi.order_id    = o.order_id
JOIN products    p  ON p.product_id   = oi.product_id
WHERE o.order_id = 14;


-- B13. check that the index is used
EXPLAIN
SELECT order_id, order_date
FROM orders
WHERE status = 'completed'
  AND order_date >= '2026-11-01';
