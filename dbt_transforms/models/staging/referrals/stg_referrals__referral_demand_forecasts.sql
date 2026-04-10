{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_referrals', 'demand_forecasts') }}
)

select * from source






