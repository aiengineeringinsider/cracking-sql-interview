CREATE TABLE dm.employee_paths (
    ancestor_id   int NOT NULL REFERENCES employees,
    descendant_id int NOT NULL REFERENCES employees,
    depth         int NOT NULL CHECK (depth >= 0),
    PRIMARY KEY (ancestor_id, descendant_id)
);
INSERT INTO dm.employee_paths
WITH RECURSIVE walk AS (
    SELECT employee_id AS ancestor_id, employee_id AS descendant_id, 0 AS depth
    FROM employees
    UNION ALL
    SELECT w.ancestor_id, e.employee_id, w.depth + 1
    FROM walk w
    JOIN employees e ON e.manager_id = w.descendant_id
)
SELECT * FROM walk;
SELECT COUNT(*) AS path_rows FROM dm.employee_paths;
-- Everyone under Alan Chen (2), at any depth, with no recursion at query time
SELECT e.full_name, e.title, p.depth
FROM dm.employee_paths p
JOIN employees e ON e.employee_id = p.descendant_id
WHERE p.ancestor_id = 2 AND p.depth > 0
ORDER BY p.depth, e.full_name;
