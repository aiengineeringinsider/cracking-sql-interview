# Cracking SQL 2027: labs

Every query in the book was run on PostgreSQL 16 against the ShopLens sample database. These are the scripts used to run and check them. Files ending in .out hold the output the book prints.

## Set up
```
createdb shoplens
psql -d shoplens -f ../src/db/shoplens.sql     # ShopLens sample data (Chapters 1 to 9)
psql -d shoplens -f ../src/db/lab.sql          # 8 unfamiliar schemas for Chapter 10
```
`src/db/gen.py` regenerates shoplens.sql.

## Folders
- deadlock/: Chapter 7 deadlock demo. Run a.sql and b.sql in two terminals at the same time; one fails with 40P01. a2/b2 show the fix (lock rows in the same order).
- ch08-data-modeling/: s1 to s15 build schema `dm` step by step (flat table, 3NF, star schema, SCD Type 2, bridge tables). all.sql runs every Chapter 8 listing in order; ex.sql checks the exercises.
- ch09-production/: setup.sql builds big_orders; the rest cover EXPLAIN, indexing, pg_stat_statements (needs `shared_preload_libraries = 'pg_stat_statements'`), blocking sessions (blk_a/b/c in three terminals), VACUUM, row-level security, unit tests, and DuckDB (duck.py, duckdia.py; `pip install duckdb`).
- ch10-interview-lab/: timed problems on the lab schemas (h = hard, p = practice, d = DDL, cq = common questions). all.sql runs every Chapter 10 solution.
- tools/: helper scripts used while writing (keyword index, NULL display formatting).
