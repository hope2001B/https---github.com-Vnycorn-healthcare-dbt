{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_training') }}
),
renamed as (
    select
        training_id,
        driver_id            as provider_id,
        course_id,
        course_name,
        course_type,
        is_required,
        assigned_date,
        due_date,
        started_at,
        completed_at,
        score,
        passed,
        certificate_url,
        created_at
    from source
)

select * from renamed






