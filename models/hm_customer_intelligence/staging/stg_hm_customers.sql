
with source as (

    select *
    from {{ source('hm_customer_data', 'hm_customers_raw') }}

),

renamed as (

    select
        customer_id::varchar(64) as customer_id,
        "FN" as has_fashion_news,
        "Active" as is_active,
        trim(club_member_status) as club_member_status,
        trim(fashion_news_frequency) as fashion_news_frequency,
        age,
        trim(postal_code) as postal_code

    from source

)

select *
from renamed
