{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'filter_usage') }}
),
renamed as (
    select
        usage_id,
        filter_id,
        customer_id          as patient_id,
        filter_value,
        session_id,
        led_to_order,
        timestamp
    from source
)

select * from renamed







