{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_preferences') }}
),
renamed as (
    select
        preference_id,
        customer_id          as patient_id,
        preference_key,
        old_value,
        preference_value,
        event_timestamp,
        preference_category,
        created_at,
        updated_at
    from source
)

select * from renamed






