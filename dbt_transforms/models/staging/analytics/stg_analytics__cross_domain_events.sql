{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('RAW_ANALYTICS', 'cross_domain_events') }}







