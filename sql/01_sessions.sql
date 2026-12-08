-- 01 · One row per session
-- GA4 has no sessions table: a session is user_pseudo_id + the ga_session_id event parameter.
-- For each session I keep the device, the acquisition medium and whether it reached each funnel step.

CREATE TEMP TABLE sessions AS
WITH events AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS ga_session_id,
    event_name,
    event_timestamp,
    device.category                 AS device,
    traffic_source.medium           AS medium,   -- first-touch medium of the user
    ecommerce.purchase_revenue_in_usd AS revenue_usd
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)
SELECT
  CONCAT(user_pseudo_id, '-', CAST(ga_session_id AS STRING)) AS session_id,
  ANY_VALUE(device)  AS device,
  ANY_VALUE(medium)  AS medium,
  DATE(TIMESTAMP_MICROS(MIN(event_timestamp)))               AS session_date,
  COUNTIF(event_name = 'view_item')        > 0 AS viewed_item,
  COUNTIF(event_name = 'add_to_cart')      > 0 AS added_to_cart,
  COUNTIF(event_name = 'begin_checkout')   > 0 AS began_checkout,
  COUNTIF(event_name = 'add_payment_info') > 0 AS added_payment,
  COUNTIF(event_name = 'purchase')         > 0 AS purchased,
  SUM(IF(event_name = 'purchase', revenue_usd, 0)) AS revenue_usd
FROM events
WHERE ga_session_id IS NOT NULL
GROUP BY user_pseudo_id, ga_session_id;

SELECT COUNT(*) AS sessions, COUNTIF(purchased) AS purchasing_sessions FROM sessions;
