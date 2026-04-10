{{
    config(
        materialized='view',
        tags=['outreach', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'email_campaigns_hist') }}
)

select * from source





