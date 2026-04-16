{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_loyalty') }}
),
renamed as (
    select
        event_id,
        customer_id          as patient_id,
        email,
        source,
        event_timestamp,
        loyalty_id,
        program_id,
        tier,
        total_points,
        available_points,
        lifetime_points,
        tier_progress_points,
        tier_qualified_at,
        tier_expires_at,
        member_since,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed






