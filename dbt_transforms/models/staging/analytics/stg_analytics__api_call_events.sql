{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('RAW_ANALYTICS', 'api_call_events') }}







