
/*
STAGE: Step 1 - Understanding Database Relationships

QUERY: 01 - Combine Customers, Transactions and Articles

PURPOSE:
Combine the three staging tables to create a detailed view of customer
purchasing activity.

EXPECTED OUTPUT:
One row per transaction line item, with customer and product attributes.
*/

SELECT
    t.customer_id,
    c.age,
    c.club_member_status,
    t.transaction_date,
    t.article_id,
    a.product_name,
    a.product_group_name,
    t.price,
    t.sales_channel_id

FROM s_user.stg_hm_transactions t

LEFT JOIN s_user.stg_hm_customers c
    ON t.customer_id = c.customer_id

LEFT JOIN s_user.stg_hm_articles a
    ON t.article_id = a.article_id

LIMIT 20;



/*
STAGE: Step 1 - Understanding Data Grain

QUERY: 02 - Transaction Records per Customer

PURPOSE:
Count the number of transaction line items associated with each customer
to understand the grain and distribution of the transaction table.

EXPECTED OUTPUT:
One row per customer, showing the number of transaction records
associated with that customer.
*/

SELECT
    customer_id,
    COUNT(*) AS transaction_records

FROM s_user.stg_hm_transactions

GROUP BY customer_id

ORDER BY transaction_records DESC

LIMIT 20;


/*
STAGE: Step 1 - Understanding Data Grain

QUERY: 03 - Purchase Occasions per Customer

PURPOSE:
Count distinct purchase dates for each customer to estimate the number
of purchasing occasions, rather than counting individual product
transaction line items.

EXPECTED OUTPUT:
One row per customer, showing the number of distinct purchase dates
and the number of transaction line items.
*/

SELECT
    customer_id,
    COUNT(DISTINCT transaction_date) AS purchase_occasions,
    COUNT(*) AS transaction_line_items

FROM s_user.stg_hm_transactions

GROUP BY customer_id

ORDER BY purchase_occasions DESC

LIMIT 20;



/*
STAGE: Step 1 - Understanding Data Grain

QUERY: 04 - Transaction Line Items per Customer per Date

PURPOSE:
Calculate the number of transaction line items recorded for each
customer on each date to understand purchasing activity within a day.

EXPECTED OUTPUT:
One row per customer and transaction date, showing the number
of recorded line items for that date.
*/

SELECT
    customer_id,
    transaction_date,
    COUNT(*) AS transaction_line_items

FROM s_user.stg_hm_transactions

GROUP BY
    customer_id,
    transaction_date

HAVING COUNT(*) > 1

ORDER BY transaction_line_items DESC

LIMIT 20;


/*
STAGE: Step 1 - Understanding Data Grain

QUERY: 05 - Article Distribution per Customer and Date

PURPOSE:
Investigate the articles recorded for a customer on a date with
an unusually high number of transaction line items.

EXPECTED OUTPUT:
One row per article, showing the number of recorded line items,
price and sales channel for the selected customer and date.
*/

SELECT
    t.article_id,
    a.product_name,
    a.product_group_name,
    t.price,
    t.sales_channel_id,
    COUNT(*) AS line_item_count

FROM s_user.stg_hm_transactions t

LEFT JOIN s_user.stg_hm_articles a
    ON t.article_id = a.article_id

WHERE t.customer_id =
    '44322c3d78cb821cd6001e947df46734adb8f9eca560086f86dab0480536e972'

AND t.transaction_date = '2019-11-19'

GROUP BY
    t.article_id,
    a.product_name,
    a.product_group_name,
    t.price,
    t.sales_channel_id

ORDER BY line_item_count DESC;



/*
STAGE: Step 1 - Data Quality and Temporal Audit

QUERY: 08 - Yearly Transaction Distribution

PURPOSE:
Examine yearly transaction activity, the number of distinct customers,
and the total recorded transaction value.

EXPECTED OUTPUT:
One row per year, showing transaction rows, distinct customers,
and total transaction value.
*/

SELECT
    EXTRACT(YEAR FROM transaction_date)::INTEGER AS transaction_year,
    COUNT(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    SUM(price) AS total_transaction_value
FROM s_user.stg_hm_transactions
GROUP BY
    EXTRACT(YEAR FROM transaction_date)
ORDER BY
    transaction_year;


/*
STAGE: Step 1 - Staging Layer Validation

QUERY: 09 - Compare Raw Sample and Staging Row Counts

PURPOSE:
Compare the number of records in each 5% sampled raw table
against its corresponding staging model.

EXPECTED OUTPUT:
Three rows showing raw counts, staging counts, and differences.
All differences should be zero.
*/

SELECT
    'transactions' AS dataset,
    (SELECT COUNT(*) FROM s_user.hm_transactions_raw) AS raw_rows,
    (SELECT COUNT(*) FROM s_user.stg_hm_transactions) AS staging_rows,
    (SELECT COUNT(*) FROM s_user.hm_transactions_raw)
      - (SELECT COUNT(*) FROM s_user.stg_hm_transactions) AS difference

UNION ALL

SELECT
    'customers',
    (SELECT COUNT(*) FROM s_user.hm_customers_raw),
    (SELECT COUNT(*) FROM s_user.stg_hm_customers),
    (SELECT COUNT(*) FROM s_user.hm_customers_raw)
      - (SELECT COUNT(*) FROM s_user.stg_hm_customers)

UNION ALL

SELECT
    'articles',
    (SELECT COUNT(*) FROM s_user.hm_articles_raw),
    (SELECT COUNT(*) FROM s_user.stg_hm_articles),
    (SELECT COUNT(*) FROM s_user.hm_articles_raw)
      - (SELECT COUNT(*) FROM s_user.stg_hm_articles);
