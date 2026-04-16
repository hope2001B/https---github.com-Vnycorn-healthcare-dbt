{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_locations') }}
),
renamed as (
    select
        location_id,
        driver_id            as provider_id,
        latitude,
        longitude,
        accuracy_meters,
        created_at,
        altitude_meters,
        speed_mph,
        heading,
        battery_level,
        is_online,
        is_on_delivery,
        order_id             as appointment_id,
        recorded_at
    from source
)

select * from renamed






