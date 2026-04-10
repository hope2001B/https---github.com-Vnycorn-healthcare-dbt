{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('RAW_ANALYTICS', 'user_journeys') }}
)

select * from source







