{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'loyalty_rewards') }}
),
renamed as (
    select
        reward_id,
        customer_id          as patient_id,
        tier_id,
        total_points,
        available_points,
        lifetime_points,
        created_at,
        updated_at
    from source
)

select * from renamed





