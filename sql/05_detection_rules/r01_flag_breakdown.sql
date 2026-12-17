-- Rule R01 (Supporting Analysis): Flag breakdown of new-country logins
-- Status: Done
-- Purpose: Compare successful vs. failed new-country logins to justify
--          filtering R01 to login_successful = TRUE only.

WITH new_country AS (
    SELECT
        login_ts,
        user_id,
        country,
        login_successful,
        is_account_takeover,
        -- Login sequence per user (to exclude the user's very first login)
        ROW_NUMBER() OVER (PARTITION BY user_id
                           ORDER BY login_ts ASC, login_id ASC) AS user_seq,
        -- Login sequence per user and country (to detect the first login from a new country)
        ROW_NUMBER() OVER (PARTITION BY user_id, country
                           ORDER BY login_ts ASC, login_id ASC) AS country_seq
    FROM logins
)

SELECT
    login_successful,
    is_account_takeover,
    COUNT(*) AS total,
    ROUND(
        COUNT(*)::numeric / SUM(COUNT(*)) OVER () * 100,
        4
    ) AS pct_of_total
FROM new_country
WHERE user_seq > 1
  AND country_seq = 1
GROUP BY login_successful, is_account_takeover
ORDER BY login_successful, is_account_takeover;