{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'loyalty_rewards_hist') }}
),
renamed as (
    select
        hist_id,
        reward_id,
        customer_id          as patient_id,
        total_points,
        tier_id,
        valid_from,
        valid_to,
        operation
    from source
)

select * from renamed





