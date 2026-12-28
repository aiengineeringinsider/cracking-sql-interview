-- Type 2: a new row per version; each fact keeps the key that was current then.
CREATE TABLE dm.dim_customer_v (
    customer_key int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id  int  NOT NULL,
    city         text,
    valid_from   date NOT NULL,
    valid_to     date NOT NULL DEFAULT DATE '9999-12-31',
    is_current   boolean NOT NULL DEFAULT true
);
INSERT INTO dm.dim_customer_v (customer_id, city, valid_from)
SELECT customer_id, city, DATE '2025-01-01' FROM customers ORDER BY customer_id;
-- Liam moves to London on 2026-07-01: close the old row, open a new one.
UPDATE dm.dim_customer_v SET valid_to = DATE '2026-07-01', is_current = false
WHERE customer_id = 2 AND is_current;
INSERT INTO dm.dim_customer_v (customer_id, city, valid_from)
VALUES (2, 'London', DATE '2026-07-01');

-- Point-in-time join: pick the version valid on the order date.
SELECT v.city, SUM(oi.quantity * oi.unit_price * (1 - COALESCE(o.discount, 0)))::numeric(12,2) AS net_revenue
FROM orders o
JOIN order_items oi     ON oi.order_id = o.order_id
JOIN dm.dim_customer_v v
  ON  v.customer_id = o.customer_id
  AND o.order_date >= v.valid_from
  AND o.order_date <  v.valid_to
WHERE o.customer_id = 2
GROUP BY v.city ORDER BY v.city;
