
with source as (

    select *
    from {{ source('hm_customer_data', 'hm_articles_raw') }}

),

renamed as (

    select
        -- Identifiers
        article_id::varchar(20) as article_id,
        product_code,
        product_type_no,
        graphical_appearance_no,
        colour_group_code,
        perceived_colour_value_id,
        perceived_colour_master_id,
        department_no,
        index_group_no,
        section_no,
        garment_group_no,

        -- Product attributes
        trim(prod_name) as product_name,
        trim(product_type_name) as product_type_name,
        trim(product_group_name) as product_group_name,
        trim(graphical_appearance_name) as graphical_appearance_name,
        trim(colour_group_name) as colour_group_name,
        trim(perceived_colour_value_name) as perceived_colour_value_name,
        trim(perceived_colour_master_name) as perceived_colour_master_name,
        trim(department_name) as department_name,
        trim(index_code) as index_code,
        trim(index_name) as index_name,
        trim(index_group_name) as index_group_name,
        trim(section_name) as section_name,
        trim(garment_group_name) as garment_group_name,
        trim(detail_desc) as detail_desc

    from source

)

select *
from renamed
