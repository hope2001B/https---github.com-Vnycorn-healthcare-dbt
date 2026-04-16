{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_tiers') }}
),
renamed as (
    select
        tier_id,
        restaurant_id        as facility_id,
        tier_name,
        tier_level,
        commission_rate,
        features,
        minimum_orders,
        minimum_revenue,
        minimum_rating,
        effective_from,
        effective_to,
        created_at,
        updated_at
    from source
)

select * from renamed





