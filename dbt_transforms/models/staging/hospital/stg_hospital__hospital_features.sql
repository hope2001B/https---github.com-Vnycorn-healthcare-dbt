{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_features') }}
),
renamed as (
    select
        feature_id,
        restaurant_id        as facility_id,
        feature_name,
        feature_type,
        is_enabled,
        enabled_at,
        disabled_at,
        settings,
        created_at,
        updated_at
    from source
)

select * from renamed





