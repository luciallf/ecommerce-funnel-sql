-- 04 · What is fixing checkout worth?
-- Run in the same BigQuery script as 01.
-- Scenario: recover a share of the sessions that began checkout but did not buy,
-- valued at the average order value of the period. Change recovery_rate in `params` to test other scenarios.

WITH params AS (
  SELECT 0.10 AS recovery_rate          -- 10 % of abandoned checkouts recovered
),
base AS (
  SELECT
    COUNTIF(began_checkout)                         AS checkouts,
    COUNTIF(purchased)                              AS purchases,
    COUNTIF(began_checkout AND NOT purchased)       AS abandoned_checkouts,
    SAFE_DIVIDE(SUM(revenue_usd), COUNTIF(purchased)) AS avg_order_value_usd,
    SUM(revenue_usd)                                AS revenue_usd
  FROM sessions
)
SELECT
  checkouts,
  purchases,
  abandoned_checkouts,
  ROUND(avg_order_value_usd, 2)                                         AS avg_order_value_usd,
  ROUND(revenue_usd, 0)                                                 AS revenue_usd_period,
  recovery_rate,
  ROUND(abandoned_checkouts * recovery_rate)                            AS extra_orders,
  ROUND(abandoned_checkouts * recovery_rate * avg_order_value_usd, 0)   AS extra_revenue_usd,
  ROUND(SAFE_DIVIDE(abandoned_checkouts * recovery_rate * avg_order_value_usd, revenue_usd) * 100, 1) AS pct_uplift
FROM base CROSS JOIN params;
