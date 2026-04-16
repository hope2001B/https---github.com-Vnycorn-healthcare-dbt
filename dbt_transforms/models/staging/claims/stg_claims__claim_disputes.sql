{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'claim_disputes') }}
),
renamed as (
    select
        dispute_id,
        dispute_uuid,
        payment_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        dispute_type,
        dispute_reason,
        amount,
        currency,
        status,
        priority,
        assigned_to,
        escalated,
        escalation_reason,
        resolution,
        resolution_notes,
        customer_contacted,
        opened_at,
        first_response_at,
        resolved_at,
        created_at,
        updated_at
    from source
)

select * from renamed






