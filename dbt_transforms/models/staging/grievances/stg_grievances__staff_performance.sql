{{
    config(
        materialized='view',
        tags=['grievances', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'agent_performance') }}
)

select * from source





