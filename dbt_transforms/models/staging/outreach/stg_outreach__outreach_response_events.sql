{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'promo_applied_events') }}
),
renamed as (
    select
        event_id,
        order_id             as appointment_id,
        promo_id,
        discount_amount,
        event_timestamp
    from source
)

select * from renamed





