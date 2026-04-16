{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'promo_code_usage') }}
),
renamed as (
    select
        usage_id,
        promo_code_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        discount_amount,
        used_at
    from source
)

select * from renamed





