{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'ad_impressions') }}
)

select * from source





