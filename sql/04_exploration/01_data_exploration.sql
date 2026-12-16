-- Purpose: High-level overview of the logins table (volume, date range,
--          unique users, login success rate, account takeovers, and attack IPs).
SELECT
	COUNT(*) AS num_logins,
	MIN(login_ts) AS min_date,
	MAX(login_ts) AS max_date,
	COUNT(DISTINCT user_id) AS num_unique_users,
	ROUND(
		COUNT(*)::numeric
		/
		NULLIF(COUNT(DISTINCT user_id), 0)
	, 4) AS avg_logins_per_user,
    ROUND(AVG(login_successful::int) * 100, 4) AS success_rate_percent,
    COUNT(*) FILTER (WHERE is_account_takeover) AS takeover_logins,
    COUNT(DISTINCT user_id) FILTER (WHERE is_account_takeover) AS users_with_takeover,
    COUNT(*) FILTER (WHERE is_attack_ip) AS logins_from_attack_ip
FROM logins;
-- Result:
-- Total logins: 31,269,264
-- Date range: 2020-02-03 to 2021-02-28
-- Unique users: 4304857
-- Avg logins per user: 7.2637
-- Successful login rate: 40.1079%
-- Account takeover rows: 141
-- Account takeover (unique users): 138
-- Logins from attack IPs: 3,096,977