{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'conversion_events') }}
),
renamed as (
    select
        event_id,
        campaign_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        event_timestamp
    from source
)

select * from renamed





