{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_grievances', 'ticket_messages_hist') }}
)

select * from source





