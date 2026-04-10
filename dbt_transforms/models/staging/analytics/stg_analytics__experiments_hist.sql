{{
    config(
        materialized='view',
        tags=['healthcare_analytics', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'experiments_hist') }}
)

select * from source







