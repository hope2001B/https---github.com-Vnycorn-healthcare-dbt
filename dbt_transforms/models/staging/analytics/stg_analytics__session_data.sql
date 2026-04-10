{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'session_data') }}
)

select * from source







