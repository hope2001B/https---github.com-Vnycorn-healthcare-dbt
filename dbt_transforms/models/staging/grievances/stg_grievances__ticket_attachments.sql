{{
    config(
        materialized='view',
        tags=['grievances', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'ticket_attachments') }}
)

select * from source





