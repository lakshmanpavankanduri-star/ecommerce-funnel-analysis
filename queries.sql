-- Project 7: Website Funnel Analysis
-- The data comes as 5 files: one list of users, and one list per page they reached.
-- Create Funnel
CREATE TABLE scaler-dsml-sql-463115.ecommerce_funnel.funnel AS 
SELECT u.user_id, u.date AS visit_date, u.device, u.sex,
CASE WHEN h.user_id IS NOT NULL THEN 1 ELSE 0 END AS reached_home,
CASE WHEN s.user_id IS NOT NULL THEN 1 ELSE 0 END AS reached_search,
CASE WHEN p.user_id IS NOT NULL THEN 1 ELSE 0 END AS reached_payment,
CASE WHEN c.user_id IS NOT NULL THEN 1 ELSE 0 END AS purchased
FROM scaler-dsml-sql-463115.ecommerce_funnel.user AS u 
LEFT JOIN scaler-dsml-sql-463115.ecommerce_funnel.home_page AS h ON u.user_id=h.user_id
LEFT JOIN scaler-dsml-sql-463115.ecommerce_funnel.search_page AS s ON u.user_id=s.user_id
LEFT JOIN scaler-dsml-sql-463115.ecommerce_funnel.payment_page AS p ON u.user_id=p.user_id
LEFT JOIN scaler-dsml-sql-463115.ecommerce_funnel.payment_confirmation AS c ON u.user_id=c.user_id

-- Step 1: how many users reach each step, and what % move on from the step before?
WITH steps AS (
      SELECT 1 AS step, 'Home Page' AS pages, SUM(reached_home) AS users FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
      UNION ALL SELECT 2, 'Search Page', SUM(reached_search) FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
      UNION ALL SELECT 3, 'Payment Page', SUM(reached_payment) FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
      UNION ALL SELECT 4, 'Purchased', SUM(purchased) FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
)
SELECT step,pages,users,
ROUND((users*100.0)/LAG(users) OVER(ORDER BY step),1) AS previous_page_conversion_pct,
ROUND((users*100.0)/FIRST_VALUE(users) OVER(ORDER BY step),2) AS overall_conversion_pct FROM steps
-- name: biggest_drop
-- Step 2: which step loses the most people? LAG compares each step with the one before.
WITH steps AS (
    SELECT 1 AS step, 'Home page' AS page,    SUM(reached_home)    AS users FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
    UNION ALL SELECT 2, 'Search page',         SUM(reached_search)          FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
    UNION ALL SELECT 3, 'Payment page',        SUM(reached_payment)         FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
    UNION ALL SELECT 4, 'Purchase confirmed',  SUM(purchased)               FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
)
SELECT
    LAG(page) OVER (ORDER BY step) || ' -> ' || page   AS transition,
    LAG(users) OVER (ORDER BY step) - users            AS users_lost
FROM steps
QUALIFY users_lost IS NOT NULL
ORDER BY users_lost DESC;

-- name: funnel_by_device
-- Step 3: is the funnel different on desktop and mobile?
SELECT device,
COUNT(*) AS visitors,
ROUND(SUM(reached_search)*100.0/SUM(reached_home),2) AS home_to_search_pct,
ROUND(SUM(reached_payment)*100.0/SUM(reached_search),2) AS search_to_payment_pct,
ROUND(SUM(purchased)*100.0/SUM(reached_payment),2) AS payment_to_purchased_pct,
ROUND(SUM(purchased)*100.0/SUM(reached_home),2) AS overall_conversion_pct 
FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel 
GROUP BY device ORDER BY overall_conversion_pct DESC

---- name: funnel_by_sex
SELECT sex,
COUNT(*) AS visitors,
ROUND(SUM(reached_search)*100.0/SUM(reached_home),2) AS home_to_search_pct,
ROUND(SUM(reached_payment)*100.0/SUM(reached_search),2) AS search_to_payment_pct,
ROUND(SUM(purchased)*100.0/SUM(reached_payment),2) AS payment_to_purchased_pct,
ROUND(SUM(purchased)*100.0/SUM(reached_home),2) AS overall_conversion_pct 
FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel 
GROUP BY sex ORDER BY overall_conversion_pct DESC

---- name: funnel_by_month
-- Step 4: did something change over time? Watch the search step.
SELECT 
      DATE_TRUNC(visit_date,MONTH) AS month,
      COUNT(*) AS visitors,
      ROUND(SUM(reached_search)*100.0/SUM(reached_home),2) AS home_to_search_pct,
ROUND(SUM(reached_payment)*100.0/SUM(reached_search),2) AS search_to_payment_pct,
ROUND(SUM(purchased)*100.0/SUM(reached_payment),2) AS payment_to_purchased_pct,
ROUND(SUM(purchased)*100.0/SUM(reached_home),2) AS overall_conversion_pct 
FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel GROUP BY month ORDER BY month

-- name: monthly_by_device
-- Step 5: split the monthly trend by device to find where the change came from.
SELECT
    DATE_TRUNC(visit_date,MONTH)                                    AS month,
    device,
    ROUND(SUM(reached_search)  * 100.0 / COUNT(*), 1)                  AS home_to_search_pct,
    ROUND(SUM(reached_payment) * 100.0 / SUM(reached_search), 1)       AS search_to_payment_pct
FROM scaler-dsml-sql-463115.ecommerce_funnel.funnel
GROUP BY month, device
ORDER BY device, month;


