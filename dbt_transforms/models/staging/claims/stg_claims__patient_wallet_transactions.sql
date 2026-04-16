{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'wallet_transactions') }}
),
renamed as (
    select
        wallet_txn_id,
        wallet_id,
        customer_id          as patient_id,
        transaction_type,
        amount,
        balance_before,
        balance_after,
        currency,
        status,
        reference_type,
        reference_id,
        description,
        payment_id,
        created_at
    from source
)

select * from renamed






