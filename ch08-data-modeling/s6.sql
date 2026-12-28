CREATE TABLE dm.k_bigint (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, payload int);
CREATE TABLE dm.k_uuid   (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, payload int);
INSERT INTO dm.k_bigint (payload) SELECT g FROM generate_series(1, 200000) g;
INSERT INTO dm.k_uuid   (payload) SELECT g FROM generate_series(1, 200000) g;
SELECT 'bigint identity' AS key_type,
       pg_size_pretty(pg_relation_size('dm.k_bigint_pkey')) AS pk_index_size
UNION ALL
SELECT 'uuid v4', pg_size_pretty(pg_relation_size('dm.k_uuid_pkey'));
