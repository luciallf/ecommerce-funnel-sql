# Where an online store loses its buyers, and what fixing it is worth

**SQL · BigQuery · GA4 · Funnel analysis**

> **Result:** the store loses most buyers on the product page, not at checkout: only 20 % of sessions that view a product add it to the cart (61,832 sessions lost, ten times more than the whole checkout loses). Even so, recovering just 10 % of abandoned checkouts is worth **$46,772 in three months (+12.9 % revenue)**.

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

![Funnel](images/funnel.png)

Of 360,129 sessions, 1.35 % end in a purchase (4,848 orders, $362,165, average order $74.70).

| Finding | Evidence |
| --- | --- |
| The biggest leak is from product page to cart | 19.7 % of product views become an add-to-cart: 61,832 sessions lost at this step, against 6,258 lost across the whole checkout |
| Inside checkout, the payment step is the weakest | 61.4 % of sessions that begin checkout add payment info, the lowest of the three checkout steps |
| Device is not the problem | Conversion is 1.32 % on desktop, 1.39 % on mobile and 1.30 % on tablet; every step is within 2 points |
| Paid search converts worst | `cpc` converts at 0.98 %, 27 % below the 1.35 % average, with the lowest add-to-cart rate (3.62 %) |
| Checkout recovery has a clear price tag | 6,261 abandoned checkouts × 10 % recovered × $74.70 = **$46,772 (+12.9 % revenue)** in the period |

Data: [`funnel.csv`](data/funnel.csv) · [`funnel_by_segment.csv`](data/funnel_by_segment.csv) · [`revenue_opportunity.csv`](data/revenue_opportunity.csv)

## Recommendation

1. **Fix the payment step first (fast, measurable).** It is the weakest checkout step and every recovered session is one step from buying. Test fewer form fields, more payment methods and an abandoned-checkout email. Target: recover 10 % of abandoned checkouts, worth $46,772 per quarter.
2. **Then test the product page.** It loses the most sessions. Showing shipping cost, delivery date and stock on the page are cheap A/B tests. Lifting add-to-cart from 19.7 % to 21.7 % would add about 1,540 carts; at the current cart-to-purchase rate (31.9 %) that is about 490 orders, or $36,700.
3. **Review paid search before raising its budget.** It converts 27 % below average. Check that ads land on the product they promise.

A mobile-specific redesign is not a priority: mobile converts as well as desktop.

## How to run it

1. Open the [BigQuery console](https://console.cloud.google.com/bigquery). The free BigQuery sandbox is enough.
2. Run `00` on its own. Then paste `01` and `02` in the same editor tab and run them together (`02`, `03` and `04` read the temporary table that `01` creates).
3. Export each result as CSV into `data/`.
4. Draw the chart: `pip install -r requirements.txt` and `python src/plot_funnel.py data/funnel.csv images/funnel.png`.

## Limitations

- `traffic_source.medium` is the user's first-touch channel, not the session's.
- The dataset is obfuscated and covers 3 months around Black Friday and Christmas, so seasonality inflates conversion.
- The `(data deleted)` medium converts at 3.12 %; it is an artefact of the obfuscation, so I leave it out of the conclusions.
- The product-page scenario assumes the extra carts convert at today's rate; in practice new carts usually convert a little worse.

---
Lucía López Fuentes · [LinkedIn](https://linkedin.com/in/luciallf) · [Portfolio](https://luciallf.github.io)
