{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('RAW_ANALYTICS', 'session_data_hist') }}







