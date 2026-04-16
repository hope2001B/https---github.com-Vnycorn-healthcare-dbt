{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_suspensions') }}
),
renamed as (
    select
        suspension_id,
        driver_id            as provider_id,
        suspension_type,
        reason,
        description,
        violation_ids,
        start_date,
        end_date,
        is_permanent,
        reinstated,
        reinstated_at,
        reinstated_by,
        reinstatement_conditions,
        created_at
    from source
)

select * from renamed






