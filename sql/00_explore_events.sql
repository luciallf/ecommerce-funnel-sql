-- 00 · Explore the raw events
-- Dataset: bigquery-public-data.ga4_obfuscated_sample_ecommerce (Google Merchandise Store, 2020-11-01 to 2021-01-31)
-- Goal: know which events exist and how many users fire each one before building the funnel.

SELECT
  event_name,
  COUNT(*)                        AS events,
  COUNT(DISTINCT user_pseudo_id)  AS users
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY event_name
ORDER BY events DESC;
