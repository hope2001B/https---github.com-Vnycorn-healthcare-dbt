{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_feedback') }}
),
renamed as (
    select
        feedback_id,
        customer_id          as patient_id,
        session_id,
        feedback_type,
        device_type,
        app_version,
        event_timestamp,
        order_id             as appointment_id,
        category,
        rating,
        comment,
        sentiment_score,
        is_resolved,
        resolved_at,
        resolved_by,
        resolution_notes,
        created_at
    from source
)

select * from renamed






