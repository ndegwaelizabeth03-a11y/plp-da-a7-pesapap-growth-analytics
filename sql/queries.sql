-- PesaPap analytics (SQLite). Questions a-h: Lab 5.1 tasks applied to PesaPap.
-- name: validation
-- Business question: How many transactions are dated before the user signed up,
-- and how much of the count, value and user base do they affect?
SELECT
 COUNT(*) AS all_txns,
 SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS pre_signup_txns,
 ROUND(100.0 * AVG(t.txn_date < u.signup_date), 2) AS pre_signup_txn_pct,
 SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount END) AS pre_signup_value,
 ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount END)
  / SUM(t.amount), 2) AS pre_signup_value_pct,
 COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date
      THEN t.user_id END) AS users_affected
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id;

-- name: setup
-- Handling: analyse only transactions dated on or after signup; raw data is unchanged.
DROP VIEW IF EXISTS valid_txns;
CREATE VIEW valid_txns AS
SELECT t.txn_id, t.user_id, t.txn_date, t.product, t.amount,
 u.signup_date, u.county, u.acquisition_channel
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date;

-- name: a
-- Business question (a): Did every table load into the database with the expected rows?
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL SELECT 'experiment', COUNT(*) FROM experiment;

-- name: b
-- Business question (b): What are the ten largest transactions by value?
SELECT v.txn_id, v.user_id, v.county, v.product, v.txn_date, v.amount
FROM valid_txns AS v
ORDER BY v.amount DESC, v.txn_id
LIMIT 10;

-- name: c
-- Business question (c): What are value, transaction count and average value per county?
SELECT v.county,
 SUM(v.amount) AS value_kes,
 COUNT(*) AS transactions,
 ROUND(AVG(v.amount), 2) AS avg_value_kes
FROM valid_txns AS v
GROUP BY v.county
ORDER BY value_kes DESC;

-- name: d
-- Business question (d): Which products have more than 2,000 transactions?
SELECT v.product, COUNT(*) AS transactions, SUM(v.amount) AS value_kes
FROM valid_txns AS v
GROUP BY v.product
HAVING COUNT(*) > 2000
ORDER BY transactions DESC;

-- name: e
-- Business question (e): How do the counties rank by transaction value?
SELECT RANK() OVER (ORDER BY SUM(v.amount) DESC) AS value_rank,
 v.county, SUM(v.amount) AS value_kes
FROM valid_txns AS v
GROUP BY v.county
ORDER BY value_rank;

-- name: f
-- Business question (f): How many transactions are Large, Medium or Small?
-- Large is KES 3,000 or more; Medium is KES 1,000 to 2,999; Small is below 1,000.
SELECT
 CASE WHEN v.amount >= 3000 THEN 'Large'
  WHEN v.amount >= 1000 THEN 'Medium'
  ELSE 'Small' END AS size_group,
 COUNT(*) AS transactions,
 SUM(v.amount) AS value_kes
FROM valid_txns AS v
GROUP BY size_group
ORDER BY value_kes DESC;

-- name: g
-- Business question (g): How is monthly value changing, allowing for partial months?
WITH monthly AS (
 SELECT
  strftime('%Y-%m', v.txn_date) AS month,
  COUNT(*) AS transactions,
  COUNT(DISTINCT v.user_id) AS active_users,
  SUM(v.amount) AS value_kes,
  CASE strftime('%Y-%m', v.txn_date)
   WHEN '2026-01' THEN 17 -- data starts 15 January
   WHEN '2026-06' THEN 13 -- data ends 13 June
   ELSE CAST(strftime('%d', MIN(v.txn_date), 'start of month',
       '+1 month', '-1 day') AS INTEGER)
  END AS days_covered
 FROM valid_txns AS v
 GROUP BY month
),
compared AS (
 SELECT m.*,
  m.value_kes / m.days_covered AS daily_value,
  LAG(m.value_kes) OVER (ORDER BY m.month) AS prev_value,
  LAG(m.value_kes / m.days_covered) OVER (ORDER BY m.month) AS prev_daily_value
 FROM monthly AS m
)
SELECT
 c.month, c.transactions, c.active_users, c.value_kes, c.days_covered,
 CASE WHEN c.month IN ('2026-01', '2026-06') THEN 'Partial' ELSE 'Complete' END AS month_status,
 ROUND(100.0 * (c.value_kes - c.prev_value) / c.prev_value, 1) AS mom_value_pct,
 ROUND(c.daily_value, 0) AS value_per_day,
 ROUND(100.0 * (c.daily_value - c.prev_daily_value) / c.prev_daily_value, 1) AS mom_daily_pct
FROM compared AS c
ORDER BY c.month;

-- name: h
-- Business question (h): How does each product's value change month to month,
-- and does the SQL total agree with pandas? (checked in the notebook)
WITH product_month AS (
 SELECT v.product,
  strftime('%Y-%m', v.txn_date) AS month,
  SUM(v.amount) AS value_kes
 FROM valid_txns AS v
 GROUP BY v.product, month
),
compared AS (
 SELECT pm.*,
  LAG(pm.value_kes) OVER (PARTITION BY pm.product ORDER BY pm.month) AS prev_value
 FROM product_month AS pm
)
SELECT c.product, c.month, c.value_kes,
 c.value_kes - c.prev_value AS change_kes,
 CASE
  WHEN c.month IN ('2026-01', '2026-06') THEN 'Partial month'
  WHEN c.value_kes > c.prev_value THEN 'Up'
  ELSE 'Down or flat'
 END AS trend
FROM compared AS c
ORDER BY c.product, c.month;
