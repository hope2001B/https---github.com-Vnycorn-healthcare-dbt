

with source as (
    select * from "healthcare"."RAW_PLATFORM"."platform_notifications"
),
renamed as (
    select
        notification_id,
        recipient_type,
        recipient_id,
        order_id             as appointment_id,
        notification_type,
        title,
        message,
        channel,
        status,
        sent_at,
        read_at,
        created_at
    from source
)

select * from renamed