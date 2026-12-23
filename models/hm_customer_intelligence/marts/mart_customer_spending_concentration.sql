
WITH ranked_customers AS (

    SELECT
        customer_id,
        total_recorded_spending::numeric AS spending,

        ROW_NUMBER() OVER (
            ORDER BY
                total_recorded_spending DESC,
                customer_id ASC
        ) AS customer_rank,

        COUNT(*) OVER () AS customer_count

    FROM {{ ref('prep_customer_spending') }}

),

total_spending AS (

    SELECT
        SUM(total_recorded_spending::numeric) AS total_spending

    FROM {{ ref('prep_customer_spending') }}

),

concentration_thresholds AS (

    SELECT *
    FROM (
        VALUES
            ('Top 1%',  0.01::numeric),
            ('Top 5%',  0.05::numeric),
            ('Top 10%', 0.10::numeric),
            ('Top 20%', 0.20::numeric)
    ) AS t(segment, share_pct)

)

SELECT
    t.segment,
    t.share_pct,

    CEIL(
        MAX(r.customer_count) * t.share_pct
    ) AS top_customer_count,

    MAX(total.total_spending) AS total_customer_spending,

    SUM(
        CASE
            WHEN r.customer_rank <=
                 CEIL(r.customer_count * t.share_pct)
            THEN r.spending
            ELSE 0::numeric
        END
    ) AS top_customers_spending,

    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN r.customer_rank <=
                     CEIL(r.customer_count * t.share_pct)
                THEN r.spending
                ELSE 0::numeric
            END
        )
        / NULLIF(MAX(total.total_spending), 0),
        2
    ) AS spending_contribution_pct

FROM ranked_customers r

CROSS JOIN concentration_thresholds t
CROSS JOIN total_spending total

GROUP BY
    t.segment,
    t.share_pct

ORDER BY
    t.share_pct;
