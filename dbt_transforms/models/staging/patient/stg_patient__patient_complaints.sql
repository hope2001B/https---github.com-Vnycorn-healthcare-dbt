{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_complaints') }}
),
renamed as (
    select
        complaint_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        complaint_type,
        severity,
        subject,
        description,
        status,
        priority,
        assigned_to,
        resolution,
        compensation_offered,
        compensation_type,
        created_at,
        updated_at,
        resolved_at
    from source
)

select * from renamed






