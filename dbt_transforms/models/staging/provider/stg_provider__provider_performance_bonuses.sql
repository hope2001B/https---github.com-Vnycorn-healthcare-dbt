{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_bonuses') }}
),
renamed as (
    select
        bonus_id,
        driver_id            as provider_id,
        bonus_type,
        bonus_name,
        bonus_amount,
        qualification_criteria,
        qualified,
        qualification_date,
        payout_id,
        status,
        expires_at,
        created_at
    from source
)

select * from renamed






