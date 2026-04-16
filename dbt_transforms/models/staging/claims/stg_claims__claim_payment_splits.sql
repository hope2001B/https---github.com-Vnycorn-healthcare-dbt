{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'encounter_payment_splits') }}
),
renamed as (
    select
        split_id,
        order_id             as appointment_id,
        payment_id,
        amount,
        payment_method,
        is_primary,
        split_reason,
        created_at
    from source
)

select * from renamed






