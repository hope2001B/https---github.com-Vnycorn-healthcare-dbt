{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'grievance_tickets') }}
)

select * from source





