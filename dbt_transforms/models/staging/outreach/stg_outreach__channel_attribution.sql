{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'channel_attribution') }}
)

select * from source





