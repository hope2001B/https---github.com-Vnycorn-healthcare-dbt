{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'fraud_alerts') }}
),
renamed as (
    select
        alert_id,
        alert_uuid,
        payment_id,
        customer_id          as patient_id,
        rule_id,
        alert_type,
        risk_score,
        risk_level,
        alert_reason,
        triggered_rules,
        status,
        auto_action_taken,
        reviewed_by,
        review_outcome,
        review_notes,
        false_positive,
        alerted_at,
        reviewed_at,
        created_at
    from source
)

select * from renamed






