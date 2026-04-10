{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_appointments', 'appointment_queue_events') }}







