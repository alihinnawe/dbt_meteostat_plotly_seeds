/*
STAGE: Exploratory Analysis 1 - Customer Monetary Value

QUERY: 01 - Calculate Total Spending per Customer

PURPOSE:
Calculate total spending and transaction line-item count for each
customer across the available observation period.

EXPECTED OUTPUT:
One row per customer, including customers with no recorded transactions.
Total spending is expressed in the dataset's normalized price units,
not EUR.
*/

SELECT
    c.customer_id,
    COUNT(t.customer_id) AS transaction_lines,
    COALESCE(SUM(t.price), 0) AS total_spending
FROM s_alihinnawe.stg_hm_customers c
LEFT JOIN s_alihinnawe.stg_hm_transactions t
    ON c.customer_id = t.customer_id
GROUP BY
    c.customer_id
ORDER BY
    total_spending DESC;

/*
STAGE: Exploratory Analysis 1 - Customer Monetary Value

QUERY: 02 - Customer Spending Distribution Summary

PURPOSE:
Calculate descriptive statistics across the complete customer-level
dataset, including customers with zero spending.

EXPECTED OUTPUT:
One summary row containing the number of customers, mean, median,
standard deviation, minimum, quartiles, maximum and zero-spending count.
*/

WITH customer_spending AS (
    SELECT
        c.customer_id,
        COALESCE(SUM(t.price), 0) AS total_spending
    FROM s_alihinnawe.stg_hm_customers c
    LEFT JOIN s_alihinnawe.stg_hm_transactions t
        ON c.customer_id = t.customer_id
    GROUP BY c.customer_id
)

SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spending)::numeric, 6) AS mean_spending,
    ROUND(
        PERCENTILE_CONT(0.50) WITHIN GROUP (
            ORDER BY total_spending
        )::numeric, 6
    ) AS median_spending,
    ROUND(STDDEV_SAMP(total_spending)::numeric, 6) AS std_deviation,
    ROUND(MIN(total_spending)::numeric, 6) AS minimum_spending,
    ROUND(
        PERCENTILE_CONT(0.25) WITHIN GROUP (
            ORDER BY total_spending
        )::numeric, 6
    ) AS q1,
    ROUND(
        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY total_spending
        )::numeric, 6
    ) AS q3,
    ROUND(MAX(total_spending)::numeric, 6) AS maximum_spending,
    COUNT(*) FILTER (
        WHERE total_spending = 0
    ) AS zero_spending_customers
FROM customer_spending;