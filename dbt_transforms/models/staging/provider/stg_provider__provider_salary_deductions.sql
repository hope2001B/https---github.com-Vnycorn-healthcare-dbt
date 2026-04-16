{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_deductions') }}
),
renamed as (
    select
        deduction_id,
        driver_id            as provider_id,
        payout_id,
        deduction_type,
        deduction_reason,
        description,
        amount,
        order_id             as appointment_id,
        created_at
    from source
)

select * from renamed






