{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_devices') }}
),
renamed as (
    select
        device_id,
        customer_id          as patient_id,
        created_at,
        updated_at,
        pages_viewed,
        device_type,
        device_name,
        device_model,
        os_version,
        app_version,
        push_token,
        is_push_enabled,
        last_active_at,
        is_current
    from source
)

select * from renamed






