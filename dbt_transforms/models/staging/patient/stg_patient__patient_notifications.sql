{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_notifications') }}
),
renamed as (
    select
        event_id,
        customer_id          as patient_id,
        notification_type,
        channel,
        delivered,
        opened,
        event_timestamp,
        notification_id,
        title,
        message,
        action_url,
        metadata,
        is_read,
        read_at,
        is_sent,
        sent_at,
        created_at
    from source
)

select * from renamed






