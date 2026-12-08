-- 03 · Funnel by device and by acquisition medium
-- Run in the same BigQuery script as 01.
-- Question: is the leak the same for everyone, or concentrated in one device or channel?

SELECT
  'device' AS dimension,
  device   AS segment,
  COUNT(*) AS sessions,
  ROUND(SAFE_DIVIDE(COUNTIF(added_to_cart),  COUNT(*)) * 100, 2)              AS pct_add_to_cart,
  ROUND(SAFE_DIVIDE(COUNTIF(began_checkout), COUNTIF(added_to_cart)) * 100, 1) AS pct_cart_to_checkout,
  ROUND(SAFE_DIVIDE(COUNTIF(purchased),      COUNTIF(began_checkout)) * 100, 1) AS pct_checkout_to_purchase,
  ROUND(SAFE_DIVIDE(COUNTIF(purchased),      COUNT(*)) * 100, 2)              AS conversion_rate
FROM sessions
GROUP BY device

UNION ALL

SELECT
  'medium',
  medium,
  COUNT(*),
  ROUND(SAFE_DIVIDE(COUNTIF(added_to_cart),  COUNT(*)) * 100, 2),
  ROUND(SAFE_DIVIDE(COUNTIF(began_checkout), COUNTIF(added_to_cart)) * 100, 1),
  ROUND(SAFE_DIVIDE(COUNTIF(purchased),      COUNTIF(began_checkout)) * 100, 1),
  ROUND(SAFE_DIVIDE(COUNTIF(purchased),      COUNT(*)) * 100, 2)
FROM sessions
GROUP BY medium
HAVING COUNT(*) >= 1000          -- ignore tiny segments
ORDER BY dimension, sessions DESC;
