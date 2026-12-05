
with source as (

    select *
    from {{ source('hm_customer_data', 'hm_transactions_raw') }}

),

renamed as (

    select
        t_dat as transaction_date,
        customer_id,
        article_id,
        price,
        sales_channel_id

    from source

)

select *
from renamed
