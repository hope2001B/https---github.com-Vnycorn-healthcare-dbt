{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'claim_refunds') }}
),
renamed as (
    select
        reason_id,
        refund_id,
        payment_id,
        amount,
        status,
        event_timestamp,
        refund_uuid,
        order_id             as appointment_id,
        customer_id          as patient_id,
        refund_type,
        currency,
        initiated_by,
        approved_by,
        external_refund_id,
        processor_response_code,
        notes,
        requested_at,
        approved_at,
        processed_at,
        completed_at,
        created_at
    from source
)

select * from renamed






