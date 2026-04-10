{{
    config(
        materialized='view',
        tags=['healthcare_analytics', 'staging']
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'experiment_variants') }}
)

select * from source







