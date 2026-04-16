{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'email_opens') }}
),
renamed as (
    select
        open_id,
        campaign_id,
        customer_id          as patient_id,
        device_type,
        event_timestamp,
        send_id,
        email_client,
        opened_at
    from source
)

select * from renamed





