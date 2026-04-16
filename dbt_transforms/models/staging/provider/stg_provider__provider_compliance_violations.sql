{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_violations') }}
),
renamed as (
    select
        violation_id,
        driver_id            as provider_id,
        order_id             as appointment_id,
        violation_type,
        violation_code,
        violation_date,
        description,
        evidence_url,
        severity,
        points,
        fine_amount,
        status,
        appealed,
        appeal_status,
        appeal_notes,
        resolved_at,
        created_at
    from source
)

select * from renamed






