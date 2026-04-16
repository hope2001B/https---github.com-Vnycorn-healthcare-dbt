{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'sms_sends') }}
),
renamed as (
    select
        send_id,
        campaign_id,
        customer_id          as patient_id,
        phone_number,
        status,
        sent_at,
        delivered_at,
        cost
    from source
)

select * from renamed





