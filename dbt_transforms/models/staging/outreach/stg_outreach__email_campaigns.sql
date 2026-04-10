{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'email_campaigns') }}
)

select * from source





