{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'resolution_outcomes') }}
)

select * from source





