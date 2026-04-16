{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'free_encounter_thresholds') }}
),
renamed as (
    select
        threshold_id,
        zone_id,
        min_order_amount,
        restaurant_id        as facility_id,
        is_active,
        created_at
    from source
)

select * from renamed





