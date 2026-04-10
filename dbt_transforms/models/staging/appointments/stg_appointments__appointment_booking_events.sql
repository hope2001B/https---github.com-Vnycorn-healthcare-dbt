{{
    config(
        materialized='view',
        tags=['appointments', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_appointments', 'appointment_booking_events') }}
),
renamed as (
    select
        event_id,
        order_id          as appointment_id,
        null::varchar     as event_type,
        null::varchar     as event_data,
        event_timestamp
    from source
)
select * from renamed
