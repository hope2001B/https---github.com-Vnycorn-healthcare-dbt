{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_certifications_earned') }}
),
renamed as (
    select
        achievement_id,
        driver_id            as provider_id,
        achievement_type,
        achievement_name,
        description,
        badge_url,
        points_earned,
        bonus_earned,
        achieved_at,
        expires_at,
        is_displayed,
        created_at
    from source
)

select * from renamed







