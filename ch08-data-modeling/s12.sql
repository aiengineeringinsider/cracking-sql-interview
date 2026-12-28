-- Type 1: overwrite. History moves with the customer.
BEGIN;
UPDATE dm.dim_customer SET city = 'London' WHERE customer_id = 2;
SELECT c.city, SUM(f.net_amount) AS net_revenue
FROM dm.fact_order_line f JOIN dm.dim_customer c USING (customer_key)
WHERE c.city IN ('Lagos', 'London')
GROUP BY c.city;
ROLLBACK;
