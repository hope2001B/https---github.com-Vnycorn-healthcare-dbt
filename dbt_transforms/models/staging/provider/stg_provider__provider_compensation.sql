{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_compensation') }}
),
renamed as (
    select
        delivery_id,
        driver_id            as provider_id,
        order_id             as appointment_id,
        tip_amount,
        event_timestamp,
        earning_id,
        earning_type,
        earning_date,
        base_amount,
        distance_amount,
        time_amount,
        surge_amount,
        bonus_amount,
        total_amount,
        currency,
        status,
        created_at
    from source
)

select * from renamed






