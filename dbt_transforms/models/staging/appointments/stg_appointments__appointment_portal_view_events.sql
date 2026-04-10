{{
  config(
    materialized='view',
    schema='staging'
  )
}}

select * from {{ source('raw_appointments', 'appointment_portal_view_events') }}







