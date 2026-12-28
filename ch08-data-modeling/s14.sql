CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE TABLE dm.plans (
    plan_id     smallint PRIMARY KEY,
    plan_name   text NOT NULL UNIQUE,
    monthly_fee numeric(8,2) NOT NULL CHECK (monthly_fee >= 0)
);
CREATE TABLE dm.subscriptions (
    subscription_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id     int      NOT NULL REFERENCES customers,
    plan_id         smallint NOT NULL REFERENCES dm.plans,
    active_during   daterange NOT NULL CHECK (NOT isempty(active_during)),
    -- one customer can never hold two subscriptions on the same day
    EXCLUDE USING gist (customer_id WITH =, active_during WITH &&)
);
INSERT INTO dm.plans VALUES (1, 'Plus', 9.00), (2, 'Pro', 19.00);
INSERT INTO dm.subscriptions (customer_id, plan_id, active_during) VALUES
  (2,  1, daterange('2026-01-01', '2026-06-01')),   -- Plus, Jan to May
  (2,  2, daterange('2026-06-01', NULL)),           -- upgrade to Pro, still active
  (10, 1, daterange('2026-03-15', '2026-09-15')),
  (5,  2, daterange('2026-08-01', NULL));
