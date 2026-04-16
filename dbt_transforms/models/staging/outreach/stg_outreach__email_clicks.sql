{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'email_clicks') }}
),
renamed as (
    select
        click_id,
        send_id,
        customer_id          as patient_id,
        link_url,
        link_name,
        clicked_at
    from source
)

select * from renamed





