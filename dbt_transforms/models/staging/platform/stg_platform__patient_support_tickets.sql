{{
    config(
        materialized='view',
        tags=['healthcare_platform', 'staging']
    )
}}

with source as (
    select * from {{ source('RAW_PLATFORM', 'support_tickets') }}
),
renamed as (
    select
        ticket_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        driver_id            as provider_id,
        restaurant_id        as facility_id,
        ticket_type,
        priority,
        status,
        subject,
        description,
        assigned_to,
        resolution,
        created_at,
        updated_at,
        resolved_at
    from source
)

select * from renamed





