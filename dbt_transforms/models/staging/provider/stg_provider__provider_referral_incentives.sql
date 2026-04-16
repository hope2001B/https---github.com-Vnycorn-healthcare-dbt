{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_referral_rewards') }}
),
renamed as (
    select
        reward_id,
        referral_id,
        driver_id            as provider_id,
        reward_type,
        reward_amount,
        milestone,
        status,
        earned_at,
        paid_at,
        payout_id,
        created_at
    from source
)

select * from renamed






