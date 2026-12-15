-- min and max date of the logins table
EXPLAIN (ANALYZE , BUFFERS)
SELECT
	MIN(login_ts) AS "min_date",
	MAX(login_ts) AS "max_date"
FROM logins;