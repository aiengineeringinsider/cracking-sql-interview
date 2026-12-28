SELECT d.year, d.quarter, p.category,
       SUM(f.quantity)   AS units,
       SUM(f.net_amount) AS net_revenue
FROM dm.fact_order_line f
JOIN dm.dim_date d    ON d.date_key = f.date_key
JOIN dm.dim_product p ON p.product_key = f.product_key
WHERE f.status IN ('delivered', 'shipped')
GROUP BY d.year, d.quarter, p.category
ORDER BY d.year, d.quarter, net_revenue DESC;
