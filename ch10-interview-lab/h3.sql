WITH RECURSIVE explode AS (
  SELECT child_part AS part, qty AS total_qty
  FROM lab.bom WHERE parent_part = 'bike'
  UNION ALL
  SELECT b.child_part, e.total_qty * b.qty        -- multiply down the path
  FROM explode e
  JOIN lab.bom b ON b.parent_part = e.part
)
SELECT e.part, SUM(e.total_qty) AS qty_per_bike, c.unit_cost,
       SUM(e.total_qty) * c.unit_cost AS cost,
       SUM(SUM(e.total_qty) * c.unit_cost) OVER () AS bike_cost
FROM explode e
JOIN lab.part_cost c ON c.part = e.part           -- every part we buy, at any level
GROUP BY e.part, c.unit_cost
ORDER BY cost DESC;
