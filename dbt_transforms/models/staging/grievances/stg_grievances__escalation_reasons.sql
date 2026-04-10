{{
    config(
        materialized='view',
        tags=['grievances', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'escalation_reasons') }}
)

select * from source





