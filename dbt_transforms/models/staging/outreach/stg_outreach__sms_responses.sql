{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'sms_responses') }}
)

select * from source





