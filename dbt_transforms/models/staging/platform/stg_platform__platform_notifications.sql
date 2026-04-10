{{
    config(
        materialized='view',
        tags=['healthcare_platform', 'staging']
    )
}}

with source as (
    select * from {{ source('RAW_PLATFORM', 'platform_notifications') }}
)

select * from source





