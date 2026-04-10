{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'search_queries') }}
)

select * from source







