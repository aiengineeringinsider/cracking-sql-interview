import duckdb
con=duckdb.connect()
con.sql("CREATE TABLE t AS SELECT * FROM (VALUES (1,'Ava', DATE '2026-01-31', 10), (2,'ben', DATE '2026-03-15', 20), (3,'Ava', DATE '2026-03-20', 30)) v(id, name, d, x)")
tests = {
 "First N rows": "SELECT id FROM t ORDER BY id LIMIT 2",
 "Case-insensitive match": "SELECT count(*) FROM t WHERE name ILIKE 'a%'",
 "Filter on a window": "SELECT id FROM t QUALIFY ROW_NUMBER() OVER (PARTITION BY name ORDER BY d DESC) = 1 ORDER BY id",
 "Date difference in days (minus)": "SELECT DATE '2026-03-15' - DATE '2026-01-31'",
 "Date difference in days (date_diff)": "SELECT date_diff('day', DATE '2026-01-31', DATE '2026-03-15')",
 "Add an interval": "SELECT DATE '2026-01-31' + INTERVAL 7 DAY",
 "Truncate to month": "SELECT date_trunc('month', DATE '2026-03-20')",
 "Join strings": "SELECT string_agg(name, ',' ORDER BY id) FROM t",
 "listagg": "SELECT listagg(name, ',') FROM t",
 "Set difference": "SELECT name FROM t EXCEPT SELECT 'ben'",
 "Upsert ON CONFLICT": "CREATE TABLE u(id INT PRIMARY KEY, v INT); INSERT INTO u VALUES (1,1); INSERT INTO u VALUES (1,5) ON CONFLICT (id) DO UPDATE SET v = EXCLUDED.v; SELECT * FROM u",
 "MERGE": "MERGE INTO u USING (SELECT 1 AS id, 9 AS v) s ON u.id = s.id WHEN MATCHED THEN UPDATE SET v = s.v WHEN NOT MATCHED THEN INSERT VALUES (s.id, s.v); SELECT * FROM u",
 "LATERAL": "SELECT t.id, l.y FROM t, LATERAL (SELECT t.x * 2 AS y) l ORDER BY t.id",
 "Median": "SELECT median(x) FROM t",
 "Conditional aggregate": "SELECT sum(x) FILTER (WHERE name = 'Ava') FROM t",
 "Auto-increment": "CREATE SEQUENCE s; CREATE TABLE k(id INT DEFAULT nextval('s') PRIMARY KEY, v INT); INSERT INTO k(v) VALUES (1),(2); SELECT * FROM k",
 "Identity": "CREATE TABLE k2(id INT GENERATED ALWAYS AS IDENTITY, v INT)",
}
for k,q in tests.items():
    try:
        r=None
        for stmt in [x for x in q.split(';') if x.strip()]:
            r=con.sql(stmt)
        print(k, '=>', r.fetchall() if r is not None else 'ok')
    except Exception as e:
        print(k, '=> ERROR', str(e).split('\n')[0][:120])
