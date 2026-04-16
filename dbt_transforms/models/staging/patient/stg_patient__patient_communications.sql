{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_patient', 'customer_communications') }}
),
renamed as (
    select
        communication_id,
        customer_id          as patient_id,
        campaign_id,
        communication_type,
        channel,
        subject,
        content,
        template_id,
        personalization_json,
        status,
        sent_at,
        delivered_at,
        opened_at,
        clicked_at,
        click_url,
        unsubscribed_at,
        created_at
    from source
)

select * from renamed






