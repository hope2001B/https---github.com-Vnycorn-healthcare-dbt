{{
    config(
        materialized='view',
        tags=['appointments', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_appointments', 'appointment_events') }}
),
renamed as (
    select
        event_id,
        order_id     as appointment_id,
        event_type,
        event_data,
        event_timestamp,
        ingested_at
    from source
)
select * from renamed
