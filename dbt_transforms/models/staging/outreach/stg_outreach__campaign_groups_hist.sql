{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'ad_groups_hist') }}
)

select * from source





