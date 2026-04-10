{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('RAW_ANALYTICS', 'event_properties') }}







