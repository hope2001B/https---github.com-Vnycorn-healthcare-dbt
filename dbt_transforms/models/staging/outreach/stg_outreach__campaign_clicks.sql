{{
    config(
        materialized='view',
        schema='staging'
    )
}}

with source as (
    select * from {{ source('raw_outreach', 'campaign_clicks') }}
),
renamed as (
    select
        event_id,
        impression_id,
        customer_id          as patient_id,
        creative_id,
        timestamp,
        click_id,
        click_cost,
        landing_page
    from source
)

select * from renamed





