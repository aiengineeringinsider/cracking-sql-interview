CREATE TABLE dm.fact_stock_daily (
    snapshot_date date NOT NULL,
    product_id    int  NOT NULL,
    on_hand       int  NOT NULL,
    PRIMARY KEY (snapshot_date, product_id)   -- grain: product per day
);
INSERT INTO dm.fact_stock_daily VALUES
 ('2026-11-28', 103, 10), ('2026-11-28', 105, 4),
 ('2026-11-29', 103,  8), ('2026-11-29', 105, 4),
 ('2026-11-30', 103,  5), ('2026-11-30', 105, 2);
SELECT product_id,
       SUM(on_hand)                                          AS wrong_sum_over_days,
       ROUND(AVG(on_hand), 2)                                AS avg_daily_stock,
       (array_agg(on_hand ORDER BY snapshot_date DESC))[1]   AS closing_stock
FROM dm.fact_stock_daily
GROUP BY product_id ORDER BY product_id;
SELECT snapshot_date, SUM(on_hand) AS total_units_in_stock   -- summing across products is fine
FROM dm.fact_stock_daily GROUP BY snapshot_date ORDER BY snapshot_date;
