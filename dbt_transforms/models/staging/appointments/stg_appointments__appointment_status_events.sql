{{
  config(
    materialized='view',
    schema='staging'
  )
}}

with source as (
  select * from {{ source('raw_appointments', 'appointment_status_events') }}
),
renamed as (
  select
    event_id,
    order_id as appointment_id,
    old_status,
    new_status,
    event_timestamp
  from source
)
select * from renamed
