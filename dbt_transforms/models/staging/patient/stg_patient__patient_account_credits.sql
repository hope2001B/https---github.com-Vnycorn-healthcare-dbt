{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'patient_credits') }}
),
renamed as (
    select
        credit_id,
        customer_id          as patient_id,
        credit_type,
        amount,
        balance,
        currency,
        source,
        source_id,
        description,
        expires_at,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed






