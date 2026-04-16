{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'gift_card_transactions') }}
),
renamed as (
    select
        gc_txn_id,
        gift_card_id,
        customer_id          as patient_id,
        transaction_type,
        amount,
        balance_before,
        balance_after,
        order_id             as appointment_id,
        payment_id,
        description,
        created_at
    from source
)

select * from renamed






