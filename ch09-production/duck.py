import duckdb
con = duckdb.connect()
def show(sql):
    print(sql.strip()); print(con.sql(sql)); print()
show("""CREATE TABLE orders AS SELECT * FROM read_csv('csv/orders.csv');""")
show("""CREATE TABLE order_items AS SELECT * FROM 'csv/order_items.csv';""")
show("""CREATE TABLE products AS SELECT * FROM 'csv/products.csv';""")
show("""DESCRIBE orders;""")
show("""
SELECT date_trunc('month', o.order_date) AS month,
       p.category,
       SUM(oi.quantity * oi.unit_price) AS gross
FROM orders o
JOIN order_items oi USING (order_id)
JOIN products p USING (product_id)
GROUP BY 1, 2
QUALIFY ROW_NUMBER() OVER (PARTITION BY month ORDER BY gross DESC) = 1
ORDER BY month
LIMIT 5;""")
show("""COPY (SELECT * FROM orders) TO 'csv/orders.parquet' (FORMAT parquet);""")
show("""SELECT status, COUNT(*) AS n FROM 'csv/orders.parquet' GROUP BY ALL ORDER BY n DESC;""")
