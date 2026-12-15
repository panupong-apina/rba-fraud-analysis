-- Run while connected to the rba_fraud database, after 01_create_tables.sql.
-- Replace <path-to> with the folder that holds the CSV on the PostgreSQL server.

COPY logins_raw
FROM '<path-to>/rba-dataset.csv'
WITH (FORMAT csv, HEADER true);

-- Convert types and turn the '-' placeholder into NULL.
INSERT INTO logins
SELECT login_id,
       login_ts,
       user_id,
       rtt_ms::numeric::integer,
       ip_address,
       country,
       NULLIF(region, '-'),
       NULLIF(city, '-'),
       asn, user_agent, browser_name_version, os_name_version, device_type,
       login_successful, is_attack_ip, is_account_takeover
FROM logins_raw;

ALTER TABLE logins ADD PRIMARY KEY (login_id);
DROP TABLE logins_raw;

-- Post-load maintenance: mark rows as visible and collect planner statistics.
-- VACUUM cannot run inside a transaction block, so run this statement on its own.
VACUUM (ANALYZE) logins;