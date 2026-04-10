{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'email_opens') }}
)

select * from source





