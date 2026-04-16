{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'ad_conversions') }}
),
renamed as (
    select
        conversion_id,
        click_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        conversion_type,
        conversion_value,
        attributed_to_campaign,
        timestamp
    from source
)

select * from renamed





