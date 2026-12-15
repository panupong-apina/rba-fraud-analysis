-- Number of unique user and average of logins
EXPLAIN (ANALYZE , BUFFERS)
SELECT
	COUNT(DISTINCT user_id) AS num_unique_users,
	ROUND(
		COUNT(*)::NUMERIC
		/
		NULLIF(COUNT(DISTINCT user_id), 0)
	, 4) AS avg_logins_per_user
FROM logins;