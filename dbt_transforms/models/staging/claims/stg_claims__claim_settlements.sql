{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'claim_settlements') }}
),
renamed as (
    select
        settlement_id,
        order_id             as appointment_id,
        transaction_id,
        processor,
        status,
        event_timestamp,
        payment_id,
        batch_id,
        settlement_amount,
        fee_amount,
        net_amount,
        currency,
        settlement_date,
        payout_date,
        reconciliation_status,
        created_at,
        updated_at
    from source
)

select * from renamed






