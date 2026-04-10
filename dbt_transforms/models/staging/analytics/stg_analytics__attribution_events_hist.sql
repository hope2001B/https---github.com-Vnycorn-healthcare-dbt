{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('RAW_ANALYTICS', 'attribution_events_hist') }}







