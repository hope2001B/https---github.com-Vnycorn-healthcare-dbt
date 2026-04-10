{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_referrals', 'demand_forecasts_hist') }}






