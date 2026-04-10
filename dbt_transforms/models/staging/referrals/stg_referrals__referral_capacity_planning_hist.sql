{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_referrals', 'capacity_planning_hist') }}






