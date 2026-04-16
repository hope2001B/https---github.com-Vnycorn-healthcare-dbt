{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_cuisines') }}
),
renamed as (
    select
        restaurant_cuisine_id,
        restaurant_id        as facility_id,
        cuisine_id,
        is_primary,
        created_at
    from source
)

select * from renamed





