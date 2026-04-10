{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_patient', 'customer_payment_methods_hist') }}






