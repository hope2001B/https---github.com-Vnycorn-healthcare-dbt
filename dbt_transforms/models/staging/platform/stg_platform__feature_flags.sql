{{
    config(
        materialized='view',
        tags=['healthcare_platform', 'staging', 'configuration']
    )
}}

with source as (
    select * from {{ source('RAW_PLATFORM', 'feature_flags') }}
)

select * from source





