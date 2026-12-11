-- Data validation: How many transactions occur before the associated user's signup date?
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN date(t.txn_date) < date(u.signup_date) THEN 1 ELSE 0 END) AS pre_signup_transactions,
    ROUND(100.0 * SUM(CASE WHEN date(t.txn_date) < date(u.signup_date) THEN 1 ELSE 0 END) / COUNT(*), 2) AS pre_signup_pct
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id;

-- Question a: What are the ten largest transactions by value?
SELECT txn_id, user_id, txn_date, product, amount
FROM transactions
ORDER BY amount DESC, txn_id
LIMIT 10;

-- Question b: What are revenue, transaction count and average transaction value by county?
SELECT
    u.county,
    ROUND(SUM(t.amount), 2) AS revenue,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY revenue DESC;

-- Question c: Which products have more than 200 transactions?
SELECT
    product,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS revenue
FROM transactions
GROUP BY product
HAVING COUNT(*) > 200
ORDER BY transaction_count DESC;

-- Question d: How do counties rank by total transaction revenue?
SELECT
    u.county,
    ROUND(SUM(t.amount), 2) AS revenue,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS revenue_rank
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY revenue_rank;

-- Question e: How many transactions fall into Large, Medium and Small value bands?
SELECT
    CASE
        WHEN amount >= 2000 THEN 'Large'
        WHEN amount >= 750 THEN 'Medium'
        ELSE 'Small'
    END AS transaction_size,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS revenue
FROM transactions
GROUP BY transaction_size
ORDER BY CASE transaction_size WHEN 'Large' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END;

-- Question f: Which acquisition channels generate the most users and transaction revenue?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS registered_users,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS revenue
FROM users AS u
LEFT JOIN transactions AS t ON t.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY revenue DESC;

-- Question g: What is monthly revenue and its month-over-month change?
-- The CTE aggregates monthly revenue and LAG compares it with the prior calendar month.
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', txn_date) AS revenue_month,
        SUM(amount) AS revenue
    FROM transactions
    GROUP BY strftime('%Y-%m', txn_date)
)
SELECT
    revenue_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(LAG(revenue) OVER (ORDER BY revenue_month), 2) AS previous_month_revenue,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY revenue_month), 2) AS mom_change,
    CASE
        WHEN LAG(revenue) OVER (ORDER BY revenue_month) IS NULL THEN 'No prior month'
        WHEN revenue > LAG(revenue) OVER (ORDER BY revenue_month) THEN 'Up'
        WHEN revenue < LAG(revenue) OVER (ORDER BY revenue_month) THEN 'Down'
        ELSE 'Flat'
    END AS mom_direction
FROM monthly_revenue
ORDER BY revenue_month;

-- Question h: How does monthly cohort retention evolve, and how does it compare with the prior cohort month?
-- Only post-signup transactions count as activity. CTE + CASE WHEN + LAG are used.
WITH valid_activity AS (
    SELECT DISTINCT
        u.user_id,
        strftime('%Y-%m', u.signup_date) AS cohort_month,
        strftime('%Y-%m', t.txn_date) AS activity_month,
        (CAST(strftime('%Y', t.txn_date) AS INTEGER) * 12
         + CAST(strftime('%m', t.txn_date) AS INTEGER))
        - (CAST(strftime('%Y', u.signup_date) AS INTEGER) * 12
         + CAST(strftime('%m', u.signup_date) AS INTEGER)) AS month_number
    FROM users AS u
    JOIN transactions AS t ON t.user_id = u.user_id
    WHERE date(t.txn_date) >= date(u.signup_date)
),
cohort_sizes AS (
    SELECT strftime('%Y-%m', signup_date) AS cohort_month, COUNT(*) AS cohort_size
    FROM users
    GROUP BY strftime('%Y-%m', signup_date)
),
cohort_activity AS (
    SELECT cohort_month, month_number, COUNT(DISTINCT user_id) AS active_users
    FROM valid_activity
    GROUP BY cohort_month, month_number
),
retention AS (
    SELECT
        ca.cohort_month,
        ca.month_number,
        cs.cohort_size,
        ca.active_users,
        1.0 * ca.active_users / cs.cohort_size AS retention_rate,
        CASE WHEN ca.month_number = 0 THEN 'Signup month'
             ELSE 'Post-signup month' END AS period_type
    FROM cohort_activity AS ca
    JOIN cohort_sizes AS cs ON cs.cohort_month = ca.cohort_month
)
SELECT
    cohort_month,
    month_number,
    cohort_size,
    active_users,
    ROUND(100.0 * retention_rate, 2) AS retention_pct,
    ROUND(100.0 * LAG(retention_rate) OVER
        (PARTITION BY cohort_month ORDER BY month_number), 2) AS prior_month_retention_pct,
    CASE WHEN month_number = 0 THEN 'Baseline'
         WHEN retention_rate > LAG(retention_rate) OVER
             (PARTITION BY cohort_month ORDER BY month_number) THEN 'Improved'
         WHEN retention_rate < LAG(retention_rate) OVER
             (PARTITION BY cohort_month ORDER BY month_number) THEN 'Declined'
         ELSE 'No prior period' END AS retention_change,
    period_type
FROM retention
ORDER BY cohort_month, month_number;
