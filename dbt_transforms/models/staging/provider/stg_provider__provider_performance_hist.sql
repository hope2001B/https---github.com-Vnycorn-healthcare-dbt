{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_provider', 'provider_performance_hist') }}






