\set VERBOSITY terse
CREATE ROLE analyst NOLOGIN;
CREATE ROLE ana LOGIN IN ROLE analyst;              -- a person who gets the analyst rights
GRANT USAGE ON SCHEMA public TO analyst;
GRANT SELECT ON orders, order_items, products TO analyst;
GRANT SELECT (customer_id, city, country, segment) ON customers TO analyst;  -- no names or emails

SET ROLE ana;
SELECT COUNT(*) AS orders_visible FROM orders;
SELECT customer_id, city FROM customers WHERE customer_id = 2;
SELECT email FROM customers WHERE customer_id = 2;
DELETE FROM orders WHERE order_id = 1001;
RESET ROLE;
