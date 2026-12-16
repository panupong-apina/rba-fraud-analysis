-- Rule R03: Successful login from a known attack IP
-- Status: Done
-- Question: What share of successful logins from flagged IPs are labelled
--           account takeover?
-- Approach: Filter on is_attack_ip and login_successful. Serves as a
--           baseline for R01 and R02.

WITH counts AS (
	SELECT
		COUNT(*) FILTER (WHERE login_successful = TRUE
						 AND is_attack_ip = TRUE
						 AND is_account_takeover = TRUE) AS true_positive,
		COUNT(*) FILTER (WHERE login_successful = TRUE
						 AND is_attack_ip = TRUE
						 AND is_account_takeover = FALSE) AS false_positive,
		COUNT(*) FILTER (WHERE login_successful = TRUE 
						 AND is_attack_ip = TRUE) AS total_alerts,
		COUNT(*) FILTER (WHERE is_account_takeover = TRUE) AS total_ato
	FROM logins
)

SELECT
	true_positive,
	false_positive,
	ROUND(
		true_positive::numeric
		/
		total_alerts
	* 100, 4) AS precision_percent,
	ROUND(
		true_positive::numeric
		/
		total_ato
	* 100, 4) AS recall_percent,
	total_alerts,
	ROUND(false_positive::numeric / NULLIF(true_positive, 0), 4) AS fp_per_tp
FROM counts;
