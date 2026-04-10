{{
    config(
        materialized='view',
        tags=['healthcare_analytics', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'app_events_hist') }}
)

select * from source







