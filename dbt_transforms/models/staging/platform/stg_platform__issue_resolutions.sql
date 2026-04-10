{{
    config(
        materialized='view',
        tags=['healthcare_platform', 'staging']
    )
}}

with source as (
    select * from {{ source('RAW_PLATFORM', 'issue_resolutions') }}
)

select * from source





