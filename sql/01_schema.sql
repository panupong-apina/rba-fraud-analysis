-- Run while connected to the rba_fraud database.
DROP TABLE IF EXISTS logins_raw;
DROP TABLE IF EXISTS logins;

-- Raw table: same column order as the CSV, lenient types.
CREATE UNLOGGED TABLE logins_raw (
    login_id INTEGER,
    login_ts TIMESTAMP,
    user_id BIGINT,
    rtt_ms TEXT,
    ip_address TEXT,
    country TEXT,
    region TEXT,
    city TEXT,
    asn INTEGER,
    user_agent TEXT,
    browser_name_version TEXT,
    os_name_version TEXT,
    device_type TEXT,
    login_successful BOOLEAN,
    is_attack_ip BOOLEAN,
    is_account_takeover BOOLEAN
);

CREATE TABLE logins (
    login_id INTEGER,
    login_ts TIMESTAMP,
    user_id BIGINT,
    rtt_ms INTEGER,
    ip_address TEXT,
    country TEXT,
    region TEXT,
    city TEXT,
    asn INTEGER,
    user_agent TEXT,
    browser_name_version TEXT,
    os_name_version TEXT,
    device_type TEXT,
    login_successful BOOLEAN,
    is_attack_ip BOOLEAN,
    is_account_takeover BOOLEAN
);
