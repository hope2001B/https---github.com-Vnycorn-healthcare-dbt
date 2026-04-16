{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_notifications') }}
),
renamed as (
    select
        notification_id,
        driver_id            as provider_id,
        notification_type,
        title,
        message,
        data,
        channel,
        priority,
        status,
        sent_at,
        delivered_at,
        read_at,
        action_taken,
        created_at
    from source
)

select * from renamed






