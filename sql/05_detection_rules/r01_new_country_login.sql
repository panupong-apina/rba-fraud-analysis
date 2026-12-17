-- Rule R01: Successful login from a country the user has not used before
-- Status: Done
-- Question: How often does a user log in successfully from a new country,
--           and how many of those logins are labelled account takeover?
-- Approach: Compare each successful login's country with the user's earlier
--           logins using window functions.
-- Condition: login_successful = TRUE
--            AND not the user's first login (user_seq > 1)
--            AND first login from that country (country_seq = 1)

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
),

counts AS (
    SELECT
        COUNT(*) FILTER (WHERE login_successful = TRUE
                         AND is_account_takeover = TRUE
                         AND country_seq = 1
                         AND user_seq > 1) AS true_positive,
        COUNT(*) FILTER (WHERE login_successful = TRUE
                         AND is_account_takeover = FALSE
                         AND country_seq = 1
                         AND user_seq > 1) AS false_positive,
        COUNT(*) FILTER (WHERE login_successful = TRUE
                         AND country_seq = 1
                         AND user_seq > 1) AS total_alerts,
        COUNT(*) FILTER (WHERE is_account_takeover = TRUE) AS total_ato
    FROM new_country
)

SELECT
    true_positive,
    false_positive,
    ROUND((true_positive::numeric / NULLIF(total_alerts, 0)) * 100, 4) AS precision_percent,
    ROUND((true_positive::numeric / NULLIF(total_ato, 0)) * 100, 4) AS recall_percent,
    total_alerts,
    ROUND(false_positive::numeric / NULLIF(true_positive, 0), 4) AS fp_per_tp
FROM counts;
