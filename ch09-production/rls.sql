\set VERBOSITY terse
CREATE ROLE partner_app NOLOGIN;
GRANT SELECT ON orders TO partner_app;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY own_channel ON orders
    FOR SELECT TO partner_app
    USING (channel = current_setting('app.channel', true));

SET ROLE partner_app;
SET app.channel = 'store';
SELECT channel, COUNT(*) FROM orders GROUP BY channel;
SET app.channel = 'web';
SELECT channel, COUNT(*) FROM orders GROUP BY channel;
RESET app.channel;
SELECT COUNT(*) AS rows_with_no_setting FROM orders;
RESET ROLE;
SELECT COUNT(*) AS owner_sees FROM orders;
