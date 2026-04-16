{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'new_user_insurance_plans') }}
),
renamed as (
    select
        promotion_id,
        customer_id          as patient_id,
        deal_id,
        promo_code,
        is_used,
        expires_at,
        used_at,
        created_at
    from source
)

select * from renamed





