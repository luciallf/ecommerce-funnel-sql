# Where an online store loses its buyers, and what fixing it is worth

**SQL · BigQuery · GA4 · Funnel analysis**

> **Result:** _[fill in after running: e.g. "X % of sessions that start checkout do not buy. Recovering 10 % of them is worth $Y in the period (+Z % revenue)."]_

## Business question

The Google Merchandise Store gets traffic but few sessions end in a purchase.
I want to answer three questions for the e-commerce manager:

1. At which step of the funnel are most sessions lost?
2. Is the loss the same on every device and channel, or concentrated in one?
3. How much revenue would a fix at the weakest step bring?

## Data

[GA4 sample e-commerce dataset](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset) (`bigquery-public-data.ga4_obfuscated_sample_ecommerce`): raw Google Analytics 4 events of the Google Merchandise Store, 1 Nov 2020 to 31 Jan 2021. It is obfuscated, so absolute numbers are illustrative but the patterns are real.

## Method

| Step | Query | What it does |
| --- | --- | --- |
| 0 | [`00_explore_events.sql`](sql/00_explore_events.sql) | Lists the events and their volume |
| 1 | [`01_sessions.sql`](sql/01_sessions.sql) | Builds one row per session from raw events (GA4 has no sessions table) using `UNNEST` on `event_params` |
| 2 | [`02_funnel.sql`](sql/02_funnel.sql) | Session → view item → add to cart → checkout → payment → purchase, with window functions for step conversion |
| 3 | [`03_funnel_by_segment.sql`](sql/03_funnel_by_segment.sql) | Same funnel by device and acquisition medium |
| 4 | [`04_revenue_opportunity.sql`](sql/04_revenue_opportunity.sql) | Values the abandoned checkouts at the average order value |

## Results

_[fill in: the funnel chart and one sentence per finding]_

![Funnel](images/funnel.png)

| Finding | Evidence |
| --- | --- |
| _Biggest drop at step …_ | _… % of sessions lost_ |
| _Device / channel that converts worst_ | _… % vs … % average_ |
| _Value of recovering 10 % of abandoned checkouts_ | _$… (+… % revenue)_ |

## Recommendation

_[fill in: 2-3 actions ranked by value, e.g. which step to test first and on which device]_

## How to run it

1. Open the [BigQuery console](https://console.cloud.google.com/bigquery). The free BigQuery sandbox is enough.
2. Run `00` on its own. Then paste `01` and `02` in the same editor tab and run them together (`02`, `03` and `04` read the temporary table that `01` creates).
3. Export each result as CSV into `data/`.
4. Draw the chart: `pip install -r requirements.txt` and `python src/plot_funnel.py data/funnel.csv images/funnel.png`.

## Limitations

- `traffic_source.medium` is the user's first-touch channel, not the session's.
- The dataset is obfuscated and covers 3 months around Black Friday and Christmas, so seasonality inflates conversion.

---
Lucía López Fuentes · [LinkedIn](https://linkedin.com/in/luciallf) · [Portfolio](https://luciallf.github.io)
