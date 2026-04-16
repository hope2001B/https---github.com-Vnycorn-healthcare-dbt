{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'sms_responses') }}
),
renamed as (
    select
        response_id,
        send_id,
        customer_id          as patient_id,
        response_text,
        response_type,
        received_at
    from source
)

select * from renamed





