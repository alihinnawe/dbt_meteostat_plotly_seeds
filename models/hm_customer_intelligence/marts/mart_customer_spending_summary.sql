WITH customer_spending AS (

    SELECT
        customer_id,
        club_member_status,
        total_recorded_spending,
        transaction_line_count
    FROM {{ ref('prep_customer_spending') }}

)

SELECT
    club_member_status,

    COUNT(*) AS customer_count,

    AVG(total_recorded_spending) AS mean_spending,

    PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY total_recorded_spending
        ) AS median_spending,

    STDDEV_SAMP(total_recorded_spending) AS spending_stddev,

    SUM(total_recorded_spending) AS total_recorded_spending,

    AVG(transaction_line_count) AS avg_transaction_lines,

    MIN(total_recorded_spending) AS min_spending,

    MAX(total_recorded_spending) AS max_spending

FROM customer_spending

GROUP BY club_member_status