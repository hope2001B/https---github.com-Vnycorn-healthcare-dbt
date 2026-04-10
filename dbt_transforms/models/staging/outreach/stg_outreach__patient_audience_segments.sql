{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'audience_segments') }}
)

select * from source





