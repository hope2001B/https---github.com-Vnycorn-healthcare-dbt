{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_goals') }}
),
renamed as (
    select
        goal_id,
        driver_id            as provider_id,
        goal_type,
        goal_name,
        description,
        target_value,
        current_value,
        unit,
        start_date,
        end_date,
        status,
        achieved_at,
        reward_earned,
        created_at
    from source
)

select * from renamed






