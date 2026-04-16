{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_locations') }}
),
renamed as (
    select
        location_id,
        restaurant_id        as facility_id,
        location_name,
        address_line1,
        address_line2,
        city,
        state,
        postal_code,
        country,
        latitude,
        longitude,
        timezone,
        is_primary,
        is_active,
        parking_info,
        delivery_instructions,
        pickup_instructions,
        created_at,
        updated_at
    from source
)

select * from renamed





