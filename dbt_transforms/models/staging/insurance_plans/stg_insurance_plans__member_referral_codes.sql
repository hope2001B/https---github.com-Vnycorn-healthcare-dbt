{{
    config(
        materialized='view',
        tags=['insurance_plans', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_insurance_plans', 'referral_codes') }}
),
renamed as (
    select
        referral_code_id,
        program_id,
        customer_id          as patient_id,
        code,
        times_used,
        total_earned,
        created_at
    from source
)

select * from renamed





