{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_patient', 'customer_reviews_written') }}






