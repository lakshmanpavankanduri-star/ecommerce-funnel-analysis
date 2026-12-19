# E-commerce Funnel Analysis

SQL analysis of a 4-step e-commerce funnel (Home → Search → Payment → Purchase) in BigQuery.

## Questions answered
The e-commerce team says sales fell this spring. The product manager asks:

1. How many visitors make it to each step: home, search, payment, purchase?
2. Which step loses the most people?
3. Is it different on mobile and desktop?
4. Did something change over time?

# The Data
https://www.kaggle.com/datasets/aerodinamicc/ecommerce-website-funnel-analysis on Kaggle. 90,400 visitors from January to April 2015, split across 5 small files:
1. user_table.csv: every visitor with date, device and sex
2. home_page_table.csv,search_page_table.csv,payment_page_table.csv,payment_confirmation_table.csv: the users who reached each page.

# How to run
1. Download the dataset from Kaggle and unzip it.
2. In BigQuery, create a dataset named `ecommerce_funnel`.
3. Load each CSV as a table: `user`, `home_page`, `search_page`,
   `payment_page`, `payment_confirmation`.
4. In `queries.sql`, replace the project ID with your own, then run the queries in order.

# Key Findings
1. Only 0.5% of visitors buy (452 out of 90400)
2. Half of visitors never search, and of those who do, only 13.3% reach payment.
3. Mobile converts 4x better than desktop (1.0% vs 0.25%), even though there are twice as many desktop visitors.
4. Conversion fell from about 0.8% in Jan/Feb to 0.2% in Mar/Apr. Splitting by device shows two separate problems:
   - Mobile: home → search dropped from ~80% to ~20%.
   - Desktop: search → payment dropped from ~16% to ~4%.

## Recommendation
Investigate what changed in March on the mobile home → search path and the
desktop search → payment path (a release, a UI change, or a tracking bug).
The data shows where conversion fell, not why.

## Tools
BigQuery SQL, Tableau Public

## Next steps
Add filters and annotations to the dashboard, and test whether the March
changes are statistically significant.
