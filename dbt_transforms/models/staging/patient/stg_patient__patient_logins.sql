{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_sessions') }}
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        device_id,
        ip_address,
        login_at,
        session_token,
        user_agent,
        location_city,
        location_country,
        started_at,
        ended_at,
        duration_seconds,
        page_views,
        is_active,
        created_at
    from source
)

select * from renamed






