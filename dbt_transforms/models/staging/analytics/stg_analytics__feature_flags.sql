{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'feature_flags') }}
),
renamed as (
    select
        event_id,
        customer_id          as patient_id,
        flag_name,
        event_timestamp,
        flag_id,
        description,
        flag_type,
        default_value,
        is_active,
        rollout_percentage,
        created_at
    from source
)

select * from renamed







