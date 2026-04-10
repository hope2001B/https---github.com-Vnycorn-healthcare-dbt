{{
    config(
        materialized='view',
        tags=['referrals', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_referrals', 'capacity_planning') }}
)

select * from source






