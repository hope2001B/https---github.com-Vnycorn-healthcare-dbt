{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_preferences') }}
),
renamed as (
    select
        preference_id,
        driver_id            as provider_id,
        preference_type,
        preference_key,
        preference_value,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed






