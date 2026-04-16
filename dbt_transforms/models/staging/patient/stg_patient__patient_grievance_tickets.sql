{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'patient_support_tickets') }}
),
renamed as (
    select
        ticket_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        ticket_number,
        category,
        subcategory,
        subject,
        description,
        priority,
        status,
        channel,
        assigned_agent_id,
        first_response_at,
        resolution_time_hours,
        satisfaction_rating,
        tags,
        created_at,
        updated_at,
        resolved_at,
        closed_at
    from source
)

select * from renamed






