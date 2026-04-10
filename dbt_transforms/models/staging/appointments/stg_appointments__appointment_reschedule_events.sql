{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_appointments', 'appointment_modification_events') }}







