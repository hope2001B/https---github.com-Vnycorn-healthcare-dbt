{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'push_notifications') }}
)

select * from source





