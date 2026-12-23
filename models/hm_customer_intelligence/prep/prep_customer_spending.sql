WITH customers AS (

    SELECT
        customer_id,
        club_member_status,
        age
    FROM {{ ref('stg_hm_customers') }}

),

customer_transactions AS (

    SELECT
        customer_id::varchar(64) AS customer_id,
        SUM(price) AS total_recorded_spending,
        COUNT(*) AS transaction_line_count

    FROM {{ ref('stg_hm_transactions') }}

    GROUP BY customer_id

),

customer_spending AS (

    SELECT
        c.customer_id,
        c.club_member_status,
        c.age,

        COALESCE(
            t.total_recorded_spending,
            0
        ) AS total_recorded_spending,

        COALESCE(
            t.transaction_line_count,
            0
        ) AS transaction_line_count

    FROM customers c

    LEFT JOIN customer_transactions t
        ON c.customer_id = t.customer_id

)

SELECT *
FROM customer_spending