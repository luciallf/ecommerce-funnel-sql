-- 02 · Overall funnel
-- Run in the same BigQuery script as 01 (it reads the temp table `sessions`).
-- Each step counts sessions that reached that step; conversion is versus the previous step and versus all sessions.

WITH steps AS (
  SELECT 1 AS step, 'Session'          AS step_name, COUNT(*)              AS sessions FROM sessions UNION ALL
  SELECT 2, 'View item',        COUNTIF(viewed_item)    FROM sessions UNION ALL
  SELECT 3, 'Add to cart',      COUNTIF(added_to_cart)  FROM sessions UNION ALL
  SELECT 4, 'Begin checkout',   COUNTIF(began_checkout) FROM sessions UNION ALL
  SELECT 5, 'Add payment info', COUNTIF(added_payment)  FROM sessions UNION ALL
  SELECT 6, 'Purchase',         COUNTIF(purchased)      FROM sessions
)
SELECT
  step,
  step_name,
  sessions,
  ROUND(SAFE_DIVIDE(sessions, LAG(sessions) OVER (ORDER BY step)) * 100, 1)   AS pct_of_previous_step,
  ROUND(SAFE_DIVIDE(sessions, FIRST_VALUE(sessions) OVER (ORDER BY step)) * 100, 2) AS pct_of_sessions,
  LAG(sessions) OVER (ORDER BY step) - sessions                                 AS sessions_lost
FROM steps
ORDER BY step;
