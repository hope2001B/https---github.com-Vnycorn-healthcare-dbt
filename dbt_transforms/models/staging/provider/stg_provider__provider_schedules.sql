{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_schedules') }}
),
renamed as (
    select
        shift_id,
        driver_id            as provider_id,
        shift_date,
        scheduled_start,
        scheduled_end,
        actual_start,
        actual_end,
        status,
        zone_id,
        break_minutes,
        deliveries_completed,
        earnings,
        created_at,
        updated_at
    from source
)

select * from renamed






