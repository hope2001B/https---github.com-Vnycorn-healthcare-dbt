{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'email_sends') }}
),
renamed as (
    select
        send_id,
        campaign_id,
        customer_id          as patient_id,
        template_id,
        subject,
        event_timestamp,
        email_address,
        status,
        sent_at,
        delivered_at,
        bounced_at,
        bounce_reason
    from source
)

select * from renamed





