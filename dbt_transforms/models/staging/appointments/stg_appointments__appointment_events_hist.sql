{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_appointments', 'appointment_events_hist') }}







