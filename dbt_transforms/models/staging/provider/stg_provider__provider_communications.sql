{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_communications') }}
),
renamed as (
    select
        communication_id,
        driver_id            as provider_id,
        communication_type,
        direction,
        channel,
        subject,
        content,
        sender_id,
        sender_type,
        recipient_id,
        recipient_type,
        status,
        sent_at,
        read_at,
        created_at
    from source
)

select * from renamed






