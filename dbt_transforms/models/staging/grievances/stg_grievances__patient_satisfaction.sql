{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'customer_satisfaction') }}
),
renamed as (
    select
        satisfaction_id,
        customer_id          as patient_id,
        overall_score,
        total_surveys,
        avg_rating,
        nps_score,
        last_survey_at,
        created_at
    from source
)

select * from renamed





