-- Purpose: Break down login counts and share by login_successful,
--          is_attack_ip, and is_account_takeover.

SELECT
	login_successful,
	is_attack_ip,
	is_account_takeover,
	COUNT(*) AS total,
	ROUND(
		COUNT(*)::numeric
		/
		SUM(COUNT(*)) OVER ()
	* 100, 4) AS pct_of_total
FROM logins
GROUP BY login_successful, is_attack_ip, is_account_takeover
ORDER BY login_successful, is_attack_ip, is_account_takeover;