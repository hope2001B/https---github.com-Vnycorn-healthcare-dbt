{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'bundle_deals') }}
),
renamed as (
    select
        bundle_id,
        name,
        description,
        original_price,
        bundle_price,
        savings_percentage,
        restaurant_id        as facility_id,
        is_active,
        created_at
    from source
)

select * from renamed





